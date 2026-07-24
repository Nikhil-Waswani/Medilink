

import 'package:flutter/material.dart';
import 'package:medilink/services/firestore.dart';

class DoctorProfileScreen extends StatefulWidget {
  final dynamic user;
  const DoctorProfileScreen(this.user, {super.key});

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  int _selectedTab = 0;
  final List<String> _tabs = [
    'About',
    'Qualifications',
    'Reviews',
    'Availability',
  ];

  final FirestoreServices _firestoreServices = FirestoreServices();
  int _patientsHelped = 0;
  int _confirmedAppointments = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final myName = widget.user[1]['fullName'] ?? '';
    final myId = widget.user[1]['id'] ?? '';

    final allConcerns = await _firestoreServices.getAllConcerns();
    final patientsHelped =
        allConcerns.where((c) {
          final responses = List.from(c['responses'] ?? []);
          return responses.any((r) => r['doctorName'] == myName);
        }).length;

    final appointments = await _firestoreServices.getAppointmentsForDoctor(
      myId,
    );
    final confirmed = appointments.where((a) => a['paid'] == true).length;

    if (!mounted) return;
    setState(() {
      _patientsHelped = patientsHelped;
      _confirmedAppointments = confirmed;
      _isLoadingStats = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            backgroundColor: Colors.white,
            elevation: 2,
            pinned: true,
            floating: false,
            expandedHeight: 80,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(color: Colors.white),
            ),
            title: _buildAppBar(),
          ),
          // Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 1024) {
                    return _buildMobileLayout();
                  } else {
                    return _buildDesktopLayout();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 1200),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Logo
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFF135BEC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medical_services,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'MediLink',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Navigation - Hidden on mobile
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 768) {
                return const SizedBox();
              }
              return Row(
                children: [
                  _buildNavItem('Find Doctors'),
                  _buildNavItem('Services'),
                  _buildNavItem('About Us'),
                  _buildNavItem('Help'),
                ],
              );
            },
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildNavItem(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Profile Card
        _buildProfileCard(),
        const SizedBox(height: 16),
        // Content Area
        _buildContentArea(),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 1200),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Sidebar
          Expanded(flex: 1, child: _buildProfileCard()),
          const SizedBox(width: 24),
          // Right Content
          Expanded(flex: 2, child: _buildContentArea()),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Profile Header
          Column(
            children: [
              const CircleAvatar(
                radius: 64,
                backgroundColor: Color(0xFF135BEC),
                child: CircleAvatar(
                  radius: 60,
                  backgroundImage: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDkScc_6kEjjU6bSh7nxJN6s8MJMuxaJ2WDU4fiQvTX1MstAAfy3-R1eymreDPYiAhWoZIX9G9NjALJtaBR0vZMrg5roMbFRo8QBasobIFzOSqp-bI54tIMoX8qm3WyVW_ivG3OTzlhaZpdtz6CtIeW-sG-tu8xIH3T3BflXiIwykjYviHlAlBNUsY8ySWC6L7LQGu4rzkZ3UQwDGJUT7iSUcgjz5tFLDX_OH3WuYQQQILNbfwZBUf71BweD2RW3gaKYMQBPzkE5akj',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dr. ${widget.user[1]['fullName'] ?? ''}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                widget.user[1]['specialization'] ?? 'General Practice',
                style: const TextStyle(
                  color: Color(0xFF135BEC),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if ((widget.user[1]['licenseNumber'] ?? '')
                  .toString()
                  .isNotEmpty) ...[
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.verified, color: Colors.green, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Verified License',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          // Profile Stats
          Row(
            children: [
              Expanded(
                child: _ProfileStat(
                  value: _isLoadingStats ? '—' : '$_patientsHelped',
                  label: 'Patients Helped',
                  icon: Icons.people_outline,
                  iconColor: Colors.grey,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileStat(
                  value: _isLoadingStats ? '—' : '$_confirmedAppointments',
                  label: 'Consultations',
                  icon: Icons.event_available,
                  iconColor: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // CTA Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF135BEC),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Book Consultation',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildActionButton(icon: Icons.favorite, label: 'Save'),
              const SizedBox(width: 24),
              _buildActionButton(icon: Icons.share, label: 'Share'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label}) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildContentArea() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Tabs
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  return _buildTab(_tabs[index], index);
                }),
              ),
            ),
          ),
          // Tab Content
          Padding(padding: const EdgeInsets.all(24), child: _buildTabContent()),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTab == index;
    return TextButton(
      onPressed: () {
        setState(() {
          _selectedTab = index;
        });
      },
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xFF135BEC) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF135BEC) : Colors.grey,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0: // About
        return _buildAboutContent();
      case 1: // Qualifications
        return _buildQualificationsContent();
      case 2: // Reviews
        return _buildReviewsContent();
      case 3: // Availability
        return _buildAvailabilityContent();
      default:
        return _buildAboutContent();
    }
  }

  Widget _buildAboutContent() {
    final name = widget.user[1]['fullName'] ?? '';
    final specialization =
        widget.user[1]['specialization'] ?? 'General Practice';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About Dr. ${name.toString().split(' ').last}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Dr. $name is available on MediLink for online consultations'
          '${specialization.toString().isNotEmpty ? ' in $specialization' : ''}. '
          'Patients can post a health concern, get an initial response, and '
          'schedule a paid appointment for a full consultation.',
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 16,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 640) {
              return Column(
                children: [
                  _buildExpertiseSection(),
                  const SizedBox(height: 16),
                  _buildLanguagesSection(),
                ],
              );
            } else {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildExpertiseSection()),
                  const SizedBox(width: 24),
                  Expanded(child: _buildLanguagesSection()),
                ],
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildExpertiseSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Areas of Expertise',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 16,
          ),
        ),
        SizedBox(height: 8),
        _BulletList(
          items: [
            'Preventive Cardiology',
            'Coronary Artery Disease',
            'Heart Failure Management',
            'Echocardiography',
          ],
        ),
      ],
    );
  }

  Widget _buildLanguagesSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Languages Spoken',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 16,
          ),
        ),
        SizedBox(height: 8),
        _BulletList(items: ['English', 'Spanish']),
      ],
    );
  }

  Widget _buildQualificationsContent() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Qualifications & Education',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 16),
        Text(
          'Qualifications content will be displayed here...',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildReviewsContent() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Patient Reviews',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 16),
        Text(
          'Reviews content will be displayed here...',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildAvailabilityContent() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Availability & Schedule',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 16),
        Text(
          'Availability content will be displayed here...',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;

  const _ProfileStat({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  final List<String> items;

  const _BulletList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          items.map((item) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }
}
