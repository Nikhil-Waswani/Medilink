import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:medilink/Consultation.dart';
import 'package:medilink/DoctorDashboard.dart';
import 'package:medilink/DoctorProfile.dart';
import 'package:medilink/LoginPage.dart';
import 'package:medilink/services/firestore.dart';

class PatientPostsScreen extends StatefulWidget {
  dynamic user;
  PatientPostsScreen(dynamic user, {super.key}) {
    this.user = user;
  }

  @override
  State<PatientPostsScreen> createState() => _PatientPostsScreenState();
}

class _PatientPostsScreenState extends State<PatientPostsScreen> {
  bool _showSidebar = false;

  List<PatientPost> _patientPosts = [];
  bool _isLoading = true;

  final Map<String, TextEditingController> _responseControllers = {};

  TextEditingController _controllerFor(String postId) =>
      _responseControllers.putIfAbsent(postId, () => TextEditingController());
  String _selectedFilter = 'all'; // 'all', 'unanswered', 'urgent'
  String _selectedSort = 'recent'; // 'recent', 'urgent', 'oldest'

  Future<void> _loadConcerns() async {
    FirestoreServices firestoreServices = FirestoreServices();
    try {
      final data = await firestoreServices.getAllConcerns();

      final posts =
          data.map((e) {
            final responses = List<Map<String, dynamic>>.from(
              (e["responses"] ?? []).map(
                (r) => Map<String, dynamic>.from(r as Map),
              ),
            );
            return PatientPost(
              id: e["id"] ?? "",
              patientId: e["userId"] ?? "",
              patientName:
                  (e["isAnonymous"] == true)
                      ? "Anonymous Patient"
                      : (e["patientName"] ?? "Patient"),
              patientAge: e["patientAge"] ?? 0,
              condition: e["category"] ?? "",
              avatarUrl:
                  e["avatarUrl"] ??
                  "https://cdn-icons-png.flaticon.com/512/149/149071.png",
              postContent: e["description"] ?? "",
              timestamp:
                  e["created_at"] is Timestamp
                      ? (e["created_at"] as Timestamp).toDate()
                      : DateTime.now(),
              urgency: e["urgency"] ?? "Low",
              tags: List<String>.from(e["symptoms"] ?? []),
              responses: responses,
            );
          }).toList();

      setState(() {
        _patientPosts = posts;
        _isLoading = false;
      });
    } catch (e) {
      print("Load concerns error: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadConcerns();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    final isTablet = MediaQuery.of(context).size.width < 1024;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: isMobile ? _buildMobileAppBar() : null,
      body: Stack(
        children: [
          // Main Content
          Row(
            children: [
              // Sidebar - Always present on desktop/tablet
              if (!isMobile) Container(width: 256, child: _buildSidebar(false)),
              // Main Content Area
              Expanded(child: _buildMainContent(isMobile, isTablet)),
            ],
          ),
          // Mobile Sidebar Overlay
          if (isMobile && _showSidebar)
            GestureDetector(
              onTap: () {
                setState(() {
                  _showSidebar = false;
                });
              },
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          if (isMobile && _showSidebar)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                child: _buildSidebar(true),
              ),
            ),
        ],
      ),
      floatingActionButton:
          isMobile && !_showSidebar
              ? FloatingActionButton(
                onPressed: () {
                  setState(() {
                    _showSidebar = true;
                  });
                },
                backgroundColor: const Color(0xFF2D6A9D),
                child: const Icon(Icons.menu, color: Colors.white),
              )
              : null,
    );
  }

  AppBar _buildMobileAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFFFFFFF),
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Color(0xFF2D6A9D)),
        onPressed: () {
          setState(() {
            _showSidebar = !_showSidebar;
          });
        },
      ),
      title: const Row(
        children: [
          Icon(Icons.health_and_safety, color: Color(0xFF2D6A9D), size: 28),
          SizedBox(width: 8),
          Text(
            'MediLink',
            style: TextStyle(
              color: Color(0xFF2D6A9D),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(bool isMobile) {
    return Material(
      elevation: isMobile ? 8 : 0,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          border:
              isMobile
                  ? null
                  : Border(right: BorderSide(color: Colors.grey.shade300)),
        ),
        child: Column(
          children: [
            if (isMobile) ...[
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          _showSidebar = false;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
            // Logo Section
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              child: Row(
                children: [
                  const Icon(
                    Icons.health_and_safety,
                    color: Color(0xFF2D6A9D),
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'MediLink',
                    style: TextStyle(
                      color: Color(0xFF2D6A9D),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // Navigation Menu
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    _buildNavItem(
                      icon: Icons.dashboard,
                      title: 'Dashboard',
                      isActive: false,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => DoctorDashboardScreen(widget.user),
                          ),
                        );
                      },
                    ),
                    _buildNavItem(
                      icon: Icons.forum,
                      title: 'Patient Posts',
                      isActive: true,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => PatientPostsScreen(widget.user),
                          ),
                        );
                      },
                    ),
                    _buildNavItem(
                      icon: Icons.calendar_month,
                      title: 'Appointments',
                      isActive: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    ConsultationChatScreen(user: widget.user),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Bottom Section
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Column(
                children: [
                  _buildNavItem(
                    icon: Icons.logout,
                    title: 'Logout',
                    isActive: false,
                    isLogout: true,
                    onTap: () {
                      Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
                    },
                  ),
                  const SizedBox(height: 16),
                  // Profile Section
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundImage: NetworkImage(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuCHFBD6puhCFy9Z3Tlahfm8Txt5wyR4tYE8CydldeTEvQIQWOIwjWi_rIAyXq_YzT9aRXRZZ2gjrYwUT9WrMLS7YGyk6NA7pc0wYlEgvdmCknaD2aabcKRyB3e33LnuPE96y8iXX3gmY0xzvqaPdoU3kDsLUkxDcZiALk1tebmxc74naxLRHBCc_utcAX0-eho8gMQ03gNvXmN4rSB01mAsR56TO8OJR8j-f6p8ES0ksnNgAmL8-5hWcBsiGuTXoO3u8YGjXVf5z-ee',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dr. ${widget.user[1]['fullName']}',
                              style: TextStyle(
                                color: Color(0xFF333333),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${widget.user[1]['specialization']}',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required bool isActive,
    bool isLogout = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF2D6A9D).withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color:
              isActive
                  ? const Color(0xFF2D6A9D)
                  : isLogout
                  ? const Color(0xFF6B7280)
                  : const Color(0xFF6B7280),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color:
                isActive
                    ? const Color(0xFF2D6A9D)
                    : isLogout
                    ? const Color(0xFF6B7280)
                    : const Color(0xFF333333),
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minLeadingWidth: 0,
        dense: true,
        onTap: () {
          onTap();
        },
      ),
    );
  }

  Widget _buildMainContent(bool isMobile, bool isTablet) {
    final filteredPosts = _getFilteredPosts();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Header
          _buildPageHeader(),
          const SizedBox(height: 24),
          // Filters and Stats
          _buildFiltersAndStats(isMobile),
          const SizedBox(height: 24),
          // Patient Posts List
          _buildPatientPostsList(filteredPosts, isMobile),
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Patient Posts',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
            letterSpacing: -0.033,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Review and respond to patient inquiries and health concerns.',
          style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }

  Widget _buildFiltersAndStats(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          // Quick Stats
          Row(
            children: [
              _buildStatItem(
                'Total Posts',
                _patientPosts.length.toString(),
                const Color(0xFF2D6A9D),
              ),
              const SizedBox(width: 16),
              _buildStatItem(
                'Pending Response',
                _getPendingCount().toString(),
                const Color(0xFFF59E0B),
              ),
              const SizedBox(width: 16),
              _buildStatItem(
                'Urgent Posts',
                _getUrgentCount().toString(),
                const Color(0xFFEF4444),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade300),
          const SizedBox(height: 16),
          // Filters
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter by',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 40,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedFilter,
                          isExpanded: true,
                          items: [
                            _buildDropdownItem('all', 'All Posts'),
                            _buildDropdownItem('unanswered', 'Needs Response'),
                            _buildDropdownItem('urgent', 'Urgent Only'),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedFilter = value!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sort by',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 40,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedSort,
                          isExpanded: true,
                          items: [
                            _buildDropdownItem('recent', 'Most Recent'),
                            _buildDropdownItem('urgent', 'Urgency Level'),
                            _buildDropdownItem('oldest', 'Oldest First'),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedSort = value!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  DropdownMenuItem<String> _buildDropdownItem(String value, String text) {
    return DropdownMenuItem(
      value: value,
      child: Text(text, style: const TextStyle(fontSize: 14)),
    );
  }

  Widget _buildPatientPostsList(List<PatientPost> posts, bool isMobile) {
    if (posts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(48),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Icon(Icons.forum_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No posts found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'There are no patient posts matching your current filters.',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          posts.map((post) => _buildPatientPostCard(post, isMobile)).toList(),
    );
  }

  Widget _buildPatientPostCard(PatientPost post, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(post.avatarUrl),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.patientName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '${post.patientAge} years • ${post.condition}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildUrgencyBadge(post.urgency),
              ],
            ),
          ),
          // Post Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.postContent,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF333333),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                // Tags
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: post.tags.map((tag) => _buildTag(tag)).toList(),
                ),
                const SizedBox(height: 12),
                // Timestamp
                Text(
                  _formatTimestamp(post.timestamp),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          // Response Section
          if (post.hasResponse) _buildResponseSection(post),
          _buildResponseInput(post),
          if (post.hasResponse) _buildScheduleAppointmentAction(post),
        ],
      ),
    );
  }

  Widget _buildScheduleAppointmentAction(PatientPost post) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: OutlinedButton.icon(
          onPressed: () => _openScheduleDialog(post),
          icon: const Icon(Icons.calendar_month, size: 18),
          label: const Text('Schedule Appointment'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF2D6A9D),
            side: const BorderSide(color: Color(0xFF2D6A9D)),
          ),
        ),
      ),
    );
  }

  Future<void> _openScheduleDialog(PatientPost post) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (time == null || !mounted) return;

    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    try {
      final firestoreServices = FirestoreServices();
      final appointmentId = await firestoreServices.createAppointment(
        concernId: post.id,
        patientId: post.patientId,
        patientName: post.patientName,
        doctorId: widget.user[1]['id'] ?? '',
        doctorName: widget.user[1]['fullName'] ?? 'Doctor',
        dateTime: dateTime,
      );

      if (!mounted) return;
      if (appointmentId != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Appointment proposed with ${post.patientName}'),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to schedule appointment'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to schedule appointment: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  Widget _buildUrgencyBadge(String urgency) {
    Color color;
    switch (urgency.toLowerCase()) {
      case 'high':
        color = const Color(0xFFEF4444);
        break;
      case 'medium':
        color = const Color(0xFFF59E0B);
        break;
      case 'low':
        color = const Color(0xFF10B981);
        break;
      default:
        color = const Color(0xFF6B7280);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        urgency,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildTag(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF2D6A9D).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        tag,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF2D6A9D),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildResponseSection(PatientPost post) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F8),
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < post.responses.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.medical_services,
                  size: 16,
                  color: Color(0xFF2D6A9D),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Dr. ${post.responses[i]['doctorName'] ?? ''}'
                    '${(post.responses[i]['doctorSpecialty'] ?? '').toString().isNotEmpty ? ' • ${post.responses[i]['doctorSpecialty']}' : ''}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D6A9D),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              post.responses[i]['response'] ?? '',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF333333),
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResponseInput(PatientPost post) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            post.hasResponse ? 'Add a second opinion:' : 'Write your response:',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controllerFor(post.id),
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Type your medical advice or response here...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                _submitResponse(post);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D6A9D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Send Response'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitResponse(PatientPost post) async {
    final controller = _controllerFor(post.id);
    final responseText = controller.text.trim();
    if (responseText.isEmpty) return;

    final firestoreServices = FirestoreServices();
    try {
      await firestoreServices.addDoctorResponse(
        concernId: post.id,
        doctorName: widget.user[1]['fullName'] ?? 'Doctor',
        doctorSpecialty: widget.user[1]['specialization'] ?? '',
        responseText: responseText,
      );

      controller.clear();
      await _loadConcerns();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Response sent successfully'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send response: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  List<PatientPost> _getFilteredPosts() {
    List<PatientPost> filtered = _patientPosts;

    // Apply filters
    switch (_selectedFilter) {
      case 'unanswered':
        filtered = filtered.where((post) => !post.hasResponse).toList();
        break;
      case 'urgent':
        filtered =
            filtered
                .where((post) => post.urgency.toLowerCase() == 'high')
                .toList();
        break;
    }

    // Apply sorting
    switch (_selectedSort) {
      case 'recent':
        filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        break;
      case 'urgent':
        filtered.sort((a, b) {
          final urgencyOrder = {'high': 3, 'medium': 2, 'low': 1};
          return urgencyOrder[b.urgency.toLowerCase()]!.compareTo(
            urgencyOrder[a.urgency.toLowerCase()]!,
          );
        });
        break;
      case 'oldest':
        filtered.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        break;
    }

    return filtered;
  }

  int _getPendingCount() {
    return _patientPosts.where((post) => !post.hasResponse).length;
  }

  int _getUrgentCount() {
    return _patientPosts
        .where((post) => post.urgency.toLowerCase() == 'high')
        .length;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  @override
  void dispose() {
    for (final controller in _responseControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

class PatientPost {
  final String id;
  final String patientId;
  final String patientName;
  final int patientAge;
  final String condition;
  final String avatarUrl;
  final String postContent;
  final DateTime timestamp;
  final String urgency;
  final List<String> tags;
  final List<Map<String, dynamic>> responses;

  bool get hasResponse => responses.isNotEmpty;

  PatientPost({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientAge,
    required this.condition,
    required this.avatarUrl,
    required this.postContent,
    required this.timestamp,
    required this.urgency,
    required this.tags,
    required this.responses,
  });
}
