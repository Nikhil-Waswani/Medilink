import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:medilink/services/firestore.dart';

class ConsultationChatScreen extends StatefulWidget {
  final dynamic user;
  final String? initialAppointmentId;

  const ConsultationChatScreen({
    required this.user,
    this.initialAppointmentId,
    super.key,
  });

  @override
  State<ConsultationChatScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _showSidebar = false;

  // Current selected chat
  int _selectedChatIndex = 0;

  // Screen size breakpoints with better handling
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;
  bool get isSmallMobile => screenWidth < 380;
  bool get isMobile => screenWidth < 768;
  bool get isTablet => screenWidth < 1024;
  bool get isDesktop => screenWidth >= 1024;
  bool get isLargeDesktop => screenWidth >= 1440;

  final FirestoreServices _firestoreServices = FirestoreServices();

  bool get _isDoctor => widget.user[1]['userType'] == 'doctor';
  String get _myId => widget.user[1]['id'] ?? '';
  String get _myName => widget.user[1]['fullName'] ?? 'You';

  // List of all chats (built from the user's confirmed & paid appointments)
  List<Chat> _chats = [];
  bool _isLoadingChats = true;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    try {
      final appointments = await _firestoreServices
          .getConfirmedAppointmentsForUser(_myId);

      final chats =
          appointments.map((a) {
            return Chat(
              appointmentId: a['id'],
              doctorName:
                  _isDoctor
                      ? (a['patientName'] ?? 'Patient')
                      : (a['doctorName'] ?? 'Doctor'),
              lastMessage: 'Tap to open the consultation',
              time: '',
              unreadCount: 0,
              isOnline: false,
              avatarUrl:
                  'https://cdn-icons-png.flaticon.com/512/149/149071.png',
            );
          }).toList();

      int initialIndex = 0;
      if (widget.initialAppointmentId != null) {
        final found = chats.indexWhere(
          (c) => c.appointmentId == widget.initialAppointmentId,
        );
        if (found != -1) initialIndex = found;
      }

      setState(() {
        _chats = chats;
        _selectedChatIndex = initialIndex;
        _isLoadingChats = false;
      });
    } catch (e) {
      print('Error loading chats: $e');
      setState(() {
        _isLoadingChats = false;
      });
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty || _chats.isEmpty) return;

    final appointmentId = _chats[_selectedChatIndex].appointmentId;
    _messageController.clear();

    _firestoreServices
        .sendMessage(
          appointmentId: appointmentId,
          senderId: _myId,
          senderName: _myName,
          text: text,
        )
        .catchError((e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to send message: $e')),
          );
        });
  }

  void _selectChat(int index) {
    setState(() {
      _selectedChatIndex = index;
      if (isMobile) {
        _showSidebar = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingChats) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_chats.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F6F8),
        appBar: AppBar(
          title: const Text('Consultations'),
          backgroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _isDoctor
                  ? 'No confirmed appointments yet. Once a patient pays for an appointment you scheduled, it will show up here.'
                  : 'No active consultations yet. Once you pay for a confirmed appointment, the chat will show up here.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: isMobile ? _buildMobileAppBar() : null,
      body: _buildResponsiveLayout(),
    );
  }

  Widget _buildResponsiveLayout() {
    if (isMobile) {
      return _buildMobileLayout();
    } else if (isTablet) {
      return _buildTabletLayout();
    } else {
      return _buildDesktopLayout();
    }
  }

  Widget _buildMobileLayout() {
    return Stack(
      children: [
        // Chat Area (always visible)
        _buildChatArea(),

        // Sidebar Overlay
        if (_showSidebar)
          GestureDetector(
            onTap: () => setState(() => _showSidebar = false),
            behavior: HitTestBehavior.translucent,
            child: Container(color: Colors.black.withOpacity(0.4)),
          ),

        // Sidebar Drawer
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          left: _showSidebar ? 0 : -screenWidth * 0.85,
          top: 0,
          bottom: 0,
          width: screenWidth * 0.85,
          child: Material(elevation: 16, child: _buildChatListSidebar(true)),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Row(
      children: [
        // Chat List Sidebar - Fixed width for tablet
        Container(
          width: isTablet && screenWidth < 900 ? 280 : 320,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(right: BorderSide(color: Colors.grey.shade300)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: _buildChatListSidebar(false),
        ),

        // Chat Area
        Expanded(child: _buildChatArea()),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Chat List Sidebar - Adaptive width for desktop
        Container(
          width: isLargeDesktop ? 400 : 350,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(right: BorderSide(color: Colors.grey.shade300)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: _buildChatListSidebar(false),
        ),

        // Chat Area
        Expanded(child: _buildChatArea()),
      ],
    );
  }

  AppBar _buildMobileAppBar() {
    final currentChat = _chats[_selectedChatIndex];
    return AppBar(
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF135BEC)),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: _buildAppBarTitle(currentChat),
      actions: _buildMobileAppBarActions(),
    );
  }

  Widget _buildAppBarTitle(Chat chat) {
    return Row(
      children: [
        // Avatar with online indicator
        Stack(
          children: [
            CircleAvatar(
              radius: isSmallMobile ? 14 : 16,
              backgroundImage: NetworkImage(chat.avatarUrl),
            ),
          ],
        ),
        SizedBox(width: isSmallMobile ? 8 : 12),
        // Doctor info - responsive text
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _truncateText(chat.doctorName, isSmallMobile ? 15 : 20),
                style: TextStyle(
                  fontSize: isSmallMobile ? 14 : 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildMobileAppBarActions() {
    return [
      if (!isSmallMobile) ...[],
      IconButton(
        icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
        onPressed: () => setState(() => _showSidebar = !_showSidebar),
      ),
    ];
  }

  Widget _buildDesktopAppBar() {
    final currentChat = _chats[_selectedChatIndex];
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isLargeDesktop ? 32 : 24,
        vertical: 12,
      ),
      child: Row(
        children: [
          // Doctor Info
          _buildDesktopAppBarInfo(currentChat),
          const Spacer(),
          // Actions
        ],
      ),
    );
  }

  Widget _buildDesktopAppBarInfo(Chat chat) {
    return Row(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: isLargeDesktop ? 24 : 22,
              backgroundImage: NetworkImage(chat.avatarUrl),
            ),
          ],
        ),
        SizedBox(width: isLargeDesktop ? 16 : 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              chat.doctorName,
              style: TextStyle(
                fontSize: isLargeDesktop ? 18 : 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChatListSidebar(bool isMobileSidebar) {
    return Column(
      children: [
        // Header
        _buildSidebarHeader(isMobileSidebar),
        // Search Bar
        if (!isMobileSidebar) _buildSearchBar(),
        // Chat List
        Expanded(child: _buildChatList()),
      ],
    );
  }

  Widget _buildSidebarHeader(bool isMobileSidebar) {
    return Container(
      padding: EdgeInsets.all(isMobileSidebar ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          if (isMobileSidebar) ...[
            const Text(
              'Your Chats',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _showSidebar = false),
            ),
          ] else ...[
            CircleAvatar(
              radius: isLargeDesktop ? 24 : 20,
              backgroundImage: const NetworkImage(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuBog60lJFEVXnTuU0tNIlOIfO0_uvWkRmccWaCqYOJdN-DFL19WAN71o-wH0RSSY_V7IQTBuLAqSJBtTYmxi2D1FG0Fg-u8qkPc3C0i81wPI2whPTKgFvv7Z4BzPN5rP2FF98RvY44eXgMTFuZlS9WvA7OVFqJz_xeTmjlWWRWNsCdGMKW5nRnRQOcAbt_SLE9-wKDQOyGTNnmZ6THlWZOEWasvKP2ntN79tHxbRE-6GzkaxM5gGAp0dkgLFCW4gkOJOLZ6V4TBxMOq',
              ),
            ),
            SizedBox(width: isLargeDesktop ? 16 : 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Consultations',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Active chats with doctors',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.search,
                color: Colors.grey,
                size: isLargeDesktop ? 24 : 20,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.all(isLargeDesktop ? 20 : 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search conversations...',
          prefixIcon: Icon(
            Icons.search,
            color: Colors.grey,
            size: isLargeDesktop ? 24 : 20,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: EdgeInsets.symmetric(
            horizontal: isLargeDesktop ? 20 : 16,
            vertical: isLargeDesktop ? 16 : 12,
          ),
          hintStyle: TextStyle(fontSize: isLargeDesktop ? 16 : 14),
        ),
      ),
    );
  }

  Widget _buildChatList() {
    return ListView.builder(
      itemCount: _chats.length,
      itemBuilder: (context, index) {
        final chat = _chats[index];
        return _buildChatListItem(chat, index);
      },
    );
  }

  Widget _buildChatListItem(Chat chat, int index) {
    final isSelected = index == _selectedChatIndex;
    final avatarSize = isLargeDesktop ? 28.0 : (isTablet ? 22.0 : 24.0);

    return Container(
      decoration: BoxDecoration(
        color:
            isSelected
                ? const Color(0xFF135BEC).withOpacity(0.1)
                : Colors.white,
        border:
            isSelected
                ? const Border(
                  left: BorderSide(color: Color(0xFF135BEC), width: 3),
                )
                : null,
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: isLargeDesktop ? 20 : 16,
          vertical: isLargeDesktop ? 12 : 8,
        ),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: avatarSize,
              backgroundImage: NetworkImage(chat.avatarUrl),
            ),
          ],
        ),
        title: Text(
          _truncateText(chat.doctorName, isLargeDesktop ? 25 : 20),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: isLargeDesktop ? 16 : 14,
            color: isSelected ? const Color(0xFF135BEC) : Colors.black87,
          ),
        ),
        subtitle: Text(
          _truncateText(chat.lastMessage, isLargeDesktop ? 30 : 25),
          style: TextStyle(
            color: isSelected ? const Color(0xFF135BEC) : Colors.grey,
            fontSize: isLargeDesktop ? 14 : 12,
          ),
        ),
        trailing: SizedBox(
          width: isLargeDesktop ? 60 : 50,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                chat.time,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF135BEC) : Colors.grey,
                  fontSize: isLargeDesktop ? 12 : 10,
                ),
              ),
              if (chat.unreadCount > 0)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF135BEC),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    chat.unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        onTap: () => _selectChat(index),
      ),
    );
  }

  Widget _buildChatArea() {
    final currentChat = _chats[_selectedChatIndex];

    return Column(
      children: [
        if (!isMobile) _buildDesktopAppBar(),
        Expanded(
          child: Container(
            color: const Color(0xFFF6F6F8),
            child: Column(
              children: [
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _firestoreServices.messagesStream(
                      currentChat.appointmentId,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Error loading messages: ${snapshot.error}'),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      final messages =
                          snapshot.data!.docs.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final ts = data['createdAt'];
                            final time =
                                ts is Timestamp
                                    ? _formatMessageTime(ts.toDate())
                                    : '';
                            return ChatMessage(
                              isDoctor: data['senderId'] != _myId,
                              message: data['text'] ?? '',
                              time: time,
                              hasFile: false,
                            );
                          }).toList();
                      return _buildMessageList(messages);
                    },
                  ),
                ),
                _buildMessageInput(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatMessageTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Widget _buildMessageList(List<ChatMessage> messages) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallMobile ? 8 : 16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Consultation started. All communication is private and encrypted.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: isSmallMobile ? 10 : 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          ...messages.map((message) => _buildMessageBubble(message)),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final currentChat = _chats[_selectedChatIndex];
    final avatarSize = isSmallMobile ? 12.0 : (isLargeDesktop ? 20.0 : 16.0);

    return Container(
      margin: EdgeInsets.only(bottom: isSmallMobile ? 8 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            message.isDoctor ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (message.isDoctor) ...[
            CircleAvatar(
              radius: avatarSize,
              backgroundImage: NetworkImage(currentChat.avatarUrl),
            ),
            SizedBox(width: isSmallMobile ? 6 : 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  message.isDoctor
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
              children: [
                if (!isSmallMobile)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${message.isDoctor ? currentChat.doctorName : 'You'} · ${message.time}',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: isSmallMobile ? 9 : 11,
                      ),
                    ),
                  ),
                if (message.hasFile)
                  _buildFileAttachment(message.message)
                else
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: screenWidth * (isMobile ? 0.75 : 0.6),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallMobile ? 12 : 16,
                      vertical: isSmallMobile ? 8 : 12,
                    ),
                    decoration: BoxDecoration(
                      color:
                          message.isDoctor
                              ? Colors.white
                              : const Color(0xFF135BEC),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(12),
                        topRight: const Radius.circular(12),
                        bottomLeft:
                            message.isDoctor
                                ? const Radius.circular(4)
                                : const Radius.circular(12),
                        bottomRight:
                            message.isDoctor
                                ? const Radius.circular(12)
                                : const Radius.circular(4),
                      ),
                      boxShadow:
                          message.isDoctor
                              ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 2,
                                  offset: const Offset(0, 1),
                                ),
                              ]
                              : null,
                    ),
                    child: Text(
                      message.message,
                      style: TextStyle(
                        color: message.isDoctor ? Colors.black87 : Colors.white,
                        fontSize: isSmallMobile ? 13 : 14,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (!message.isDoctor) ...[
            SizedBox(width: isSmallMobile ? 6 : 8),
            CircleAvatar(
              radius: avatarSize,
              backgroundImage: const NetworkImage(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuBog60lJFEVXnTuU0tNIlOIfO0_uvWkRmccWaCqYOJdN-DFL19WAN71o-wH0RSSY_V7IQTBuLAqSJBtTYmxi2D1FG0Fg-u8qkPc3C0i81wPI2whPTKgFvv7Z4BzPN5rP2FF98RvY44eXgMTFuZlS9WvA7OVFqJz_xeTmjlWWRWNsCdGMKW5nRnRQOcAbt_SLE9-wKDQOyGTNnmZ6THlWZOEWasvKP2ntN79tHxbRE-6GzkaxM5gGAp0dkgLFCW4gkOJOLZ6V4TBxMOq',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFileAttachment(String fileName) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: screenWidth * (isMobile ? 0.75 : 0.6),
      ),
      padding: EdgeInsets.all(isSmallMobile ? 10 : 12),
      decoration: BoxDecoration(
        color: const Color(0xFF135BEC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.description,
            color: Colors.white,
            size: isSmallMobile ? 20 : 24,
          ),
          SizedBox(width: isSmallMobile ? 6 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmallMobile ? 12 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '1.2 MB',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: isSmallMobile ? 10 : 12,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: isSmallMobile ? 8 : 16),
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.download,
              color: Colors.white,
              size: isSmallMobile ? 16 : 18,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.all(isSmallMobile ? 8 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.attach_file,
                color: Colors.grey,
                size: isSmallMobile ? 18 : 24,
              ),
            ),
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Type your message here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(color: Color(0xFF135BEC)),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isSmallMobile ? 12 : 16,
                    vertical: isSmallMobile ? 12 : 16,
                  ),
                  hintStyle: TextStyle(fontSize: isSmallMobile ? 14 : 16),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            SizedBox(width: isSmallMobile ? 6 : 8),
            Container(
              width: isSmallMobile ? 44 : 50,
              height: isSmallMobile ? 44 : 50,
              decoration: const BoxDecoration(
                color: Color(0xFF135BEC),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _sendMessage,
                icon: Icon(
                  Icons.send,
                  color: Colors.white,
                  size: isSmallMobile ? 18 : 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}

class ChatMessage {
  final bool isDoctor;
  final String message;
  final String time;
  final bool hasFile;

  ChatMessage({
    required this.isDoctor,
    required this.message,
    required this.time,
    required this.hasFile,
  });
}

class Chat {
  final String appointmentId;
  final String doctorName;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isOnline;
  final String avatarUrl;

  Chat({
    required this.appointmentId,
    required this.doctorName,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    required this.isOnline,
    required this.avatarUrl,
  });
}
