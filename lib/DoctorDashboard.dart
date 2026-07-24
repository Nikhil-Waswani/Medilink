import 'package:flutter/material.dart';
import 'package:medilink/Consultation.dart';
import 'package:medilink/DoctorAppointments.dart';
import 'package:medilink/DoctorProfile.dart';
import 'package:medilink/LoginPage.dart';
import 'package:medilink/PatientPosts.dart';
import 'package:medilink/services/firestore.dart';

class DoctorDashboardScreen extends StatefulWidget {
  dynamic user;
  DoctorDashboardScreen(dynamic user, {super.key}) {
    this.user = user;
  }

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  bool _showSidebar = false;
  final List<CalendarDay> _calendarDays = [
    CalendarDay(day: 1, hasAppointment: false),
    CalendarDay(day: 2, hasAppointment: false),
    CalendarDay(day: 3, hasAppointment: false),
    CalendarDay(day: 4, hasAppointment: false),
    CalendarDay(day: 5, hasAppointment: true, isToday: true),
    CalendarDay(day: 6, hasAppointment: false),
    CalendarDay(day: 7, hasAppointment: false),
    CalendarDay(day: 8, hasAppointment: false),
    CalendarDay(day: 9, hasAppointment: false),
    CalendarDay(day: 10, hasAppointment: false),
    CalendarDay(day: 11, hasAppointment: false),
    CalendarDay(day: 12, hasAppointment: true),
    CalendarDay(day: 13, hasAppointment: false),
    CalendarDay(day: 14, hasAppointment: false),
    CalendarDay(day: 15, hasAppointment: false),
    CalendarDay(day: 16, hasAppointment: false),
    CalendarDay(day: 17, hasAppointment: false),
    CalendarDay(day: 18, hasAppointment: false),
    CalendarDay(day: 19, hasAppointment: true),
    CalendarDay(day: 20, hasAppointment: false),
    CalendarDay(day: 21, hasAppointment: false),
    CalendarDay(day: 22, hasAppointment: false),
    CalendarDay(day: 23, hasAppointment: false),
    CalendarDay(day: 24, hasAppointment: false),
    CalendarDay(day: 25, hasAppointment: false),
    CalendarDay(day: 26, hasAppointment: false),
    CalendarDay(day: 27, hasAppointment: false),
    CalendarDay(day: 28, hasAppointment: false),
    CalendarDay(day: 29, hasAppointment: false),
    CalendarDay(day: 30, hasAppointment: false),
    CalendarDay(day: 31, hasAppointment: false),
  ];

  List<Activity> _recentActivities = [];
  bool _isLoadingActivities = true;

  @override
  void initState() {
    super.initState();
    _loadRecentActivities();
  }

  Future<void> _loadRecentActivities() async {
    final doctorId = widget.user[1]['id'] ?? '';
    final appointments = await FirestoreServices().getAppointmentsForDoctor(
      doctorId,
    );

    final activities =
        appointments.take(5).map((a) {
          final paid = a['paid'] == true;
          final patientName = a['patientName'] ?? 'a patient';
          return Activity(
            icon: paid ? Icons.task_alt : Icons.event_available,
            title:
                paid
                    ? 'Appointment with $patientName confirmed'
                    : 'Appointment proposed with $patientName',
            time: paid ? 'Confirmed' : 'Awaiting payment',
            color: paid ? const Color(0xFF4CAF50) : const Color(0xFF2D6A9D),
          );
        }).toList();

    if (!mounted) return;
    setState(() {
      _recentActivities = activities;
      _isLoadingActivities = false;
    });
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
      title: Row(
        children: [
          const Icon(
            Icons.health_and_safety,
            color: Color(0xFF2D6A9D),
            size: 28,
          ),
          const SizedBox(width: 8),
          const Text(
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
                      isActive: true,
                      actionPage: DoctorDashboardScreen(widget.user),
                    ),
                    _buildNavItem(
                      icon: Icons.forum,
                      title: 'Patient Posts',
                      isActive: false,
                      actionPage: PatientPostsScreen(widget.user),
                    ),
                    _buildNavItem(
                      icon: Icons.calendar_month,
                      title: 'Appointments',
                      isActive: false,
                      actionPage: DoctorAppointmentsScreen(widget.user),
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
                    actionPage: LoginScreen(),
                  ),

                  const SizedBox(height: 16),
                  // Profile Section
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => DoctorProfileScreen(widget.user),
                        ),
                      );
                    },
                    child: Row(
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
    dynamic actionPage,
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
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => actionPage),
          );
        },
      ),
    );
  }

  Widget _buildMainContent(bool isMobile, bool isTablet) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Heading
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, Dr. ${widget.user[1]['fullName']}!',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                  letterSpacing: -0.033,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Here\'s a summary of your activity today.',
                style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Stats Cards
          FutureBuilder<List<Map<String, dynamic>>>(
            future: FirestoreServices().getAppointmentsForDoctor(
              widget.user[1]['id'] ?? '',
            ),
            builder: (context, snapshot) {
              final appts = snapshot.data ?? [];
              final upcoming = appts.where((a) => a['paid'] == true).length;
              final earnings = upcoming * 155;
              final isWaiting =
                  snapshot.connectionState == ConnectionState.waiting;

              return GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                      isMobile
                          ? 2
                          : isTablet
                          ? 2
                          : 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isMobile ? 1.2 : 1.5,
                ),
                children: [
                  _StatCard(
                    title: 'Confirmed Appointments',
                    value: isWaiting ? '—' : '$upcoming',
                    valueColor: const Color(0xFF333333),
                  ),
                  _StatCard(
                    title: 'Earnings (Confirmed)',
                    value: isWaiting ? '—' : '\$$earnings',
                    valueColor: const Color(0xFF4CAF50),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),
          // Appointments and Recent Activity
          isMobile ? _buildMobileLayout() : _buildDesktopLayout(isTablet),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Calendar
        _buildCalendarSection(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDesktopLayout(bool isTablet) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Calendar
        Expanded(flex: 2, child: _buildCalendarSection()),
      ],
    );
  }

  Widget _buildCalendarSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appointments',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
              letterSpacing: -0.015,
            ),
          ),
          const SizedBox(height: 16),
          // Calendar Header
          Container(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.chevron_left,
                    color: Color(0xFF333333),
                  ),
                  style: IconButton.styleFrom(
                    shape: const CircleBorder(),
                    backgroundColor: Colors.transparent,
                  ),
                ),
                const Expanded(
                  child: Text(
                    'October 2023',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.chevron_right,
                    color: Color(0xFF333333),
                  ),
                  style: IconButton.styleFrom(
                    shape: const CircleBorder(),
                    backgroundColor: Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Week Days Header
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
            ),
            itemCount: 7,
            itemBuilder: (context, index) {
              final days = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
              return Container(
                height: 48,
                alignment: Alignment.center,
                child: Text(
                  days[index],
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B7280),
                    letterSpacing: 0.015,
                  ),
                ),
              );
            },
          ),
          // Calendar Days
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
            ),
            itemCount: _calendarDays.length + 3, // +3 for empty starting days
            itemBuilder: (context, index) {
              if (index < 3) {
                // Empty days at start
                return Container(
                  height: 48,
                  alignment: Alignment.center,
                  child: const Text(''),
                );
              }

              final dayIndex = index - 3;
              if (dayIndex >= _calendarDays.length) {
                return Container(
                  height: 48,
                  alignment: Alignment.center,
                  child: const Text(''),
                );
              }

              final day = _calendarDays[dayIndex];
              return Container(
                height: 48,
                alignment: Alignment.center,
                child:
                    day.isToday
                        ? Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFF2D6A9D),
                            shape: BoxShape.circle,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                day.day.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Positioned(
                                bottom: 6,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                        : day.hasAppointment
                        ? Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              day.day.toString(),
                              style: const TextStyle(
                                color: Color(0xFF333333),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Positioned(
                              bottom: 6,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2D6A9D),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        )
                        : Text(
                          day.day.toString(),
                          style: const TextStyle(
                            color: Color(0xFF333333),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
              );
            },
          ),
        ],
      ),
    );
  }

  /* Widget _buildRecentActivitySection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
              letterSpacing: -0.015,
            ),
          ),
          const SizedBox(height: 16),
          if (_isLoadingActivities)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_recentActivities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No recent activity yet.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            Column(
              children:
                  _recentActivities
                      .map((activity) => _buildActivityItem(activity))
                      .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(Activity activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: activity.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(activity.icon, color: activity.color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    color: Color(0xFF333333),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  activity.time,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  } */
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: valueColor,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarDay {
  final int day;
  final bool hasAppointment;
  final bool isToday;

  CalendarDay({
    required this.day,
    this.hasAppointment = false,
    this.isToday = false,
  });
}

class Activity {
  final IconData icon;
  final String title;
  final String time;
  final Color color;

  Activity({
    required this.icon,
    required this.title,
    required this.time,
    required this.color,
  });
}
