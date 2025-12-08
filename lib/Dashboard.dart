import 'package:flutter/material.dart';
import 'package:medilink/AllConsultations.dart';
import 'package:medilink/Consultation.dart';
import 'package:medilink/LoginPage.dart';
import 'package:medilink/PostConcern.dart';

enum ConsultationStatus { responseReceived, awaitingResponse, closed }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isSidebarOpen = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth >= 1200;
    final isMediumScreen = screenWidth >= 768 && screenWidth < 1200;
    final isSmallScreen = screenWidth < 768;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar:
          isSmallScreen
              ? AppBar(
                backgroundColor: Colors.white,
                leading: IconButton(
                  icon: Icon(
                    _isSidebarOpen ? Icons.menu_open : Icons.menu,
                    color: const Color(0xFF135BEC),
                  ),
                  onPressed: () {
                    setState(() {
                      _isSidebarOpen = !_isSidebarOpen;
                    });
                  },
                ),
                title: const Row(
                  children: [
                    Icon(Icons.health_and_safety, color: Color(0xFF135BEC)),
                    SizedBox(width: 8),
                    Text(
                      'MediLink',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              )
              : null,
      body: Stack(
        children: [
          Row(
            children: [
              // Sidebar only on medium/large screen
              if (!isSmallScreen)
                _buildSidebar(isSmallScreen, screenWidth, isMediumScreen),
              // Main content
              Flexible(
                fit: FlexFit.tight,
                child: _buildMainContent(isSmallScreen, isMediumScreen),
              ),
            ],
          ),
          // Overlay sidebar for mobile
          if (isSmallScreen && _isSidebarOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  setState(() => _isSidebarOpen = false);
                },
                child: Container(color: Colors.black.withOpacity(0.3)),
              ),
            ),
          if (isSmallScreen && _isSidebarOpen)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: screenWidth * 0.8,
              child: _buildSidebar(isSmallScreen, screenWidth, isMediumScreen),
            ),
        ],
      ),
    );
  }

  Widget _buildSidebar(
    bool isSmallScreen,
    double screenWidth,
    bool isMediumScreen,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width:
          isSmallScreen
              ? screenWidth * 0.8
              : isMediumScreen
              ? 240
              : 280,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.shade200)),
        boxShadow:
            isSmallScreen
                ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(2, 0),
                  ),
                ]
                : null,
      ),
      child: Column(
        children: [
          if (isSmallScreen) ...[
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _isSidebarOpen = false;
                  });
                },
              ),
            ),
          ],
          // Logo
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            child: Row(
              children: [
                Icon(
                  Icons.health_and_safety,
                  color: const Color(0xFF135BEC),
                  size: isSmallScreen ? 28 : 32,
                ),
                SizedBox(width: isSmallScreen ? 8 : 12),
                const Text(
                  'MediLink',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildNavItem(
                        icon: Icons.dashboard,
                        title: 'Dashboard',
                        isActive: true,
                        isSmallScreen: isSmallScreen,
                        onTap: () {
                          // Already on Dashboard, so do nothing or just close sidebar
                          if (isSmallScreen) {
                            setState(() {
                              _isSidebarOpen = false;
                            });
                          }
                        },
                      ),
                      _buildNavItem(
                        icon: Icons.add_circle_outline,
                        title: 'Post a Concern',
                        isSmallScreen: isSmallScreen,
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PostConcernScreen(),
                            ),
                          );
                        },
                      ),
                      _buildNavItem(
                        icon: Icons.description_outlined,
                        title: 'My Consultations',
                        isSmallScreen: isSmallScreen,
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MyConsultationsScreen(),
                            ),
                          );
                        },
                      ),
                      _buildNavItem(
                        icon: Icons.chat_outlined,
                        title: 'Chat',
                        isSmallScreen: isSmallScreen,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ConsultationChatScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // User Profile
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: isSmallScreen ? 16 : 20,
                        backgroundImage: const NetworkImage(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuCJNPOjdYODDHp8hCgx2JkJKpytSsRA2iIeKZQ2vYSWLth1lGpWecZfWVG8q4QeiTVqdgRTBfq73lFqshGm_s1_2XTICIIBQQu6KvFqBB7E8TyzC3AEHDuDO-UTfxjkyFail9Du6Xz6huWuqGIclqJSlrJtFoI8iLkWA5iHXqSIABEKaSVXZJWMnLEZYUNEGqFfaZ95SJXq3vppkjz-9lMCocdH_MD9mKSCLaVHfpfD9e3G8R7kltCesHYe_TldsRpVSetnJ5v-XOcg',
                        ),
                      ),
                      SizedBox(width: isSmallScreen ? 8 : 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Laura Evans',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              'laura.evans@email.com',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 12 : 16,
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.logout,
                      color: Colors.grey,
                      size: isSmallScreen ? 18 : 20,
                    ),
                    title: Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 13 : 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 8 : 12,
                    ),
                    minLeadingWidth: 0,
                    dense: true,
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (Route) => false,
                      );
                    },
                  ),
                ),
                SizedBox(height: isSmallScreen ? 12 : 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(bool isSmallScreen, bool isMediumScreen) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(
        isSmallScreen
            ? 16
            : isMediumScreen
            ? 24
            : 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          isSmallScreen
              ? _buildMobileHeader()
              : _buildDesktopHeader(isMediumScreen),
          SizedBox(height: isSmallScreen ? 24 : 32),
          // Stats
          _buildStatsSection(isSmallScreen, isMediumScreen),
          SizedBox(height: isSmallScreen ? 24 : 32),
          // Consultations
          _buildConsultationsSection(isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildMobileHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back, Laura!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
                letterSpacing: -0.033,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Here's a summary of your health activity.",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PostConcernScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF135BEC),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 20),
                SizedBox(width: 8),
                Text(
                  'Post a New Health Concern',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.015,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopHeader(bool isMediumScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, Laura!',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                  letterSpacing: -0.033,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "Here's a summary of your health activity.",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        if (!isMediumScreen) ...[
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PostConcernScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF135BEC),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 20),
                SizedBox(width: 8),
                Text(
                  'Post a New Health Concern',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.015,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatsSection(bool isSmallScreen, bool isMediumScreen) {
    final crossAxisCount =
        isSmallScreen
            ? 1
            : isMediumScreen
            ? 2
            : 3;

    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isSmallScreen ? 1.2 : 1.5,
      ),
      children: const [_StatCard(title: 'Active Concerns', value: '2')],
    );
  }

  Widget _buildConsultationsSection(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Consultations',
          style: TextStyle(
            fontSize: isSmallScreen ? 20 : 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            letterSpacing: -0.015,
          ),
        ),
        const SizedBox(height: 16),
        isSmallScreen
            ? const _ConsultationsListMobile()
            : const _ConsultationsTable(),
      ],
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    bool isActive = false,
    required bool isSmallScreen,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF135BEC).withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? const Color(0xFF135BEC) : Colors.grey.shade600,
          size: isSmallScreen ? 18 : 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: isSmallScreen ? 13 : 14,
            fontWeight: FontWeight.w500,
            color: isActive ? const Color(0xFF135BEC) : Colors.grey.shade800,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 8 : 12,
        ),
        minLeadingWidth: 0,
        dense: true,
        onTap: onTap, // Use the passed onTap function directly
      ),
    );
  }
}

// -------------------- StatCard --------------------
class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 768;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: isSmallScreen ? 4 : 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isSmallScreen ? 28 : 36,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- ConsultationsTable --------------------
class _ConsultationsTable extends StatelessWidget {
  const _ConsultationsTable();

  @override
  Widget build(BuildContext context) {
    final isMediumScreen = MediaQuery.of(context).size.width < 1200;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: isMediumScreen ? 3 : 2,
                  child: const _TableHeaderCell(text: 'Concern'),
                ),
                if (!isMediumScreen)
                  Expanded(
                    flex: 2,
                    child: const _TableHeaderCell(text: 'Doctor'),
                  ),
                Expanded(
                  flex: isMediumScreen ? 2 : 2,
                  child: const _TableHeaderCell(text: 'Date'),
                ),
                Expanded(
                  flex: isMediumScreen ? 2 : 2,
                  child: const _TableHeaderCell(text: 'Status'),
                ),
                const Expanded(flex: 1, child: _TableHeaderCell(text: '')),
              ],
            ),
          ),
          // Table Rows
          const _ConsultationRow(
            concern: 'Persistent Headache',
            doctor: 'Dr. Alan Grant',
            date: '2023-10-25',
            status: ConsultationStatus.responseReceived,
          ),
          const _ConsultationRow(
            concern: 'Follow-up: Skin Rash',
            doctor: 'Dr. Ellie Sattler',
            date: '2023-10-22',
            status: ConsultationStatus.awaitingResponse,
          ),
          const _ConsultationRow(
            concern: 'General Checkup Inquiry',
            doctor: 'Dr. Ian Malcolm',
            date: '2023-09-15',
            status: ConsultationStatus.closed,
          ),
          // Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyConsultationsScreen(),
                  ),
                );
              },
              child: const Text(
                'View all consultations',
                style: TextStyle(
                  color: Color(0xFF135BEC),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableHeaderCell extends StatelessWidget {
  final String text;
  const _TableHeaderCell({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _ConsultationRow extends StatelessWidget {
  final String concern;
  final String doctor;
  final String date;
  final ConsultationStatus status;

  const _ConsultationRow({
    required this.concern,
    required this.doctor,
    required this.date,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isMediumScreen = MediaQuery.of(context).size.width < 1200;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: isMediumScreen ? 3 : 2,
            child: _TableCell(text: concern),
          ),
          if (!isMediumScreen)
            Expanded(flex: 2, child: _TableCell(text: doctor)),
          Expanded(flex: isMediumScreen ? 2 : 2, child: _TableCell(text: date)),
          Expanded(
            flex: isMediumScreen ? 2 : 2,
            child: _StatusCell(status: status),
          ),
          const Expanded(flex: 1, child: Text(" ")),
        ],
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  const _TableCell({required this.text});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Text("djfndshbjsadvasghd"),
    );
  }
}

class _StatusCell extends StatelessWidget {
  final ConsultationStatus status;
  const _StatusCell({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case ConsultationStatus.responseReceived:
        color = Colors.green;
        text = 'Response Received';
        break;
      case ConsultationStatus.awaitingResponse:
        color = Colors.orange;
        text = 'Awaiting Response';
        break;
      case ConsultationStatus.closed:
        color = Colors.grey;
        text = 'Closed';
        break;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// -------------------- Mobile List View --------------------
class _ConsultationsListMobile extends StatelessWidget {
  const _ConsultationsListMobile();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _ConsultationCardMobile(
          concern: 'Persistent Headache',
          doctor: 'Dr. Alan Grant',
          date: '2023-10-25',
          status: ConsultationStatus.responseReceived,
        ),
        _ConsultationCardMobile(
          concern: 'Follow-up: Skin Rash',
          doctor: 'Dr. Ellie Sattler',
          date: '2023-10-22',
          status: ConsultationStatus.awaitingResponse,
        ),
        _ConsultationCardMobile(
          concern: 'General Checkup Inquiry',
          doctor: 'Dr. Ian Malcolm',
          date: '2023-09-15',
          status: ConsultationStatus.closed,
        ),
      ],
    );
  }
}

class _ConsultationCardMobile extends StatelessWidget {
  final String concern;
  final String doctor;
  final String date;
  final ConsultationStatus status;

  const _ConsultationCardMobile({
    required this.concern,
    required this.doctor,
    required this.date,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case ConsultationStatus.responseReceived:
        color = Colors.green;
        text = 'Response Received';
        break;
      case ConsultationStatus.awaitingResponse:
        color = Colors.orange;
        text = 'Awaiting Response';
        break;
      case ConsultationStatus.closed:
        color = Colors.grey;
        text = 'Closed';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(concern, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Doctor: $doctor', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Text('Date: $date', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              text,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
