import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:medilink/Consultation.dart';
import 'package:medilink/Dashboard.dart';
import 'package:medilink/LoginPage.dart';
import 'package:medilink/PaymentPage.dart';
import 'package:medilink/PostConcern.dart';
import 'package:medilink/services/firestore.dart';

enum ConsultationStatus { responseReceived, awaitingResponse, closed }

class MyConsultationsScreen extends StatefulWidget {
  dynamic user;
  MyConsultationsScreen(dynamic user, {super.key}) {
    this.user = user;
  }

  @override
  State<MyConsultationsScreen> createState() => _MyConsultationsScreenState();
}

class _MyConsultationsScreenState extends State<MyConsultationsScreen> {
  bool _isSidebarOpen = false;
  String _selectedFilter = 'All';
  final FirestoreServices _firestoreServices = FirestoreServices();

  final List<Consultation> _consultations = [];

  List<Consultation> get _filteredConsultations {
    if (_selectedFilter == 'All') return _consultations;
    if (_selectedFilter == 'With Response') {
      return _consultations
          .where(
            (c) =>
                c.status == ConsultationStatus.responseReceived &&
                c.doctorResponses.isNotEmpty,
          )
          .toList();
    }
    if (_selectedFilter == 'Awaiting Response') {
      return _consultations
          .where((c) => c.status == ConsultationStatus.awaitingResponse)
          .toList();
    }
    if (_selectedFilter == 'Closed') {
      return _consultations
          .where((c) => c.status == ConsultationStatus.closed)
          .toList();
    }
    return _consultations;
  }

  @override
  void initState() {
    // TODO: implement initState
    setState(() {
      _addConcernsToList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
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
              if (!isSmallScreen) _buildSidebar(isSmallScreen),
              Flexible(
                fit: FlexFit.tight,
                child: _buildMainContent(isSmallScreen),
              ),
            ],
          ),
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
              child: _buildSidebar(isSmallScreen),
            ),
        ],
      ),
    );
  }

  Widget _buildSidebar(bool isSmallScreen) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isSmallScreen ? MediaQuery.of(context).size.width * 0.8 : 280,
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
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            child: Row(
              children: [
                const Icon(
                  Icons.health_and_safety,
                  color: Color(0xFF135BEC),
                  size: 32,
                ),
                const SizedBox(width: 12),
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
                        isSmallScreen: isSmallScreen,
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => DashboardScreen(widget.user),
                            ),
                          );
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
                              builder:
                                  (context) => PostConcernScreen(widget.user),
                            ),
                          );
                        },
                      ),
                      _buildNavItem(
                        icon: Icons.description_outlined,
                        title: 'My Consultations',
                        isActive: true,
                        isSmallScreen: isSmallScreen,
                        onTap: () {},
                      ),
                      _buildNavItem(
                        icon: Icons.add_circle_outline,
                        title: 'chat',
                        isSmallScreen: isSmallScreen,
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
                const Spacer(),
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
                        radius: 20,
                        backgroundImage: NetworkImage(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuCJNPOjdYODDHp8hCgx2JkJKpytSsRA2iIeKZQ2vYSWLth1lGpWecZfWVG8q4QeiTVqdgRTBfq73lFqshGm_s1_2XTICIIBQQu6KvFqBB7E8TyzC3AEHDuDO-UTfxjkyFail9Du6Xz6huWuqGIclqJSlrJtFoI8iLkWA5iHXqSIABEKaSVXZJWMnLEZYUNEGqFfaZ95SJXq3vppkjz-9lMCocdH_MD9mKSCLaVHfpfD9e3G8R7kltCesHYe_TldsRpVSetnJ5v-XOcg',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.user[1]['fullName']}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              '${widget.user[1]['email']}',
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
                    leading: const Icon(
                      Icons.logout,
                      color: Colors.grey,
                      size: 20,
                    ),
                    title: const Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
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

  Widget _buildMainContent(bool isSmallScreen) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isSmallScreen),
          const SizedBox(height: 32),
          _buildFilterSection(),
          const SizedBox(height: 24),
          _buildConsultationsList(isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isSmallScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Consultations',
                style: TextStyle(
                  fontSize: isSmallScreen ? 28 : 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                  letterSpacing: -0.033,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Review all your health concerns and doctor responses',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        if (!isSmallScreen) ...[
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => PostConcernScreen(widget.user),
                ),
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
                  'New Consultation',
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

  Widget _buildFilterSection() {
    final filters = ['All', 'With Response', 'Awaiting Response', 'Closed'];

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children:
          filters.map((filter) {
            final isSelected = _selectedFilter == filter;
            return FilterChip(
              selected: isSelected,
              label: Text(filter),
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFF135BEC).withOpacity(0.1),
              checkmarkColor: const Color(0xFF135BEC),
              labelStyle: TextStyle(
                color:
                    isSelected ? const Color(0xFF135BEC) : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color:
                      isSelected
                          ? const Color(0xFF135BEC)
                          : Colors.grey.shade300,
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildConsultationsList(bool isSmallScreen) {
    if (_filteredConsultations.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No consultations found',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          _filteredConsultations.map((consultation) {
            return _ConsultationCard(
              consultation: consultation,
              isSmallScreen: isSmallScreen,
              user: widget.user,
            );
          }).toList(),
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
        onTap: onTap,
      ),
    );
  }

  void _addConcernsToList() async {
    List<Map<String, dynamic>> allconcerns =
        await _firestoreServices.getUserConcerns();
    for (Map<String, dynamic> concern in allconcerns) {
      final rawResponses = List<Map<String, dynamic>>.from(
        (concern['responses'] ?? []).map(
          (r) => Map<String, dynamic>.from(r as Map),
        ),
      );
      final responses =
          rawResponses
              .map(
                (r) => DoctorResponse(
                  doctorName: r['doctorName'] ?? 'Doctor',
                  doctorSpecialty: r['doctorSpecialty'] ?? '',
                  response: r['response'] ?? '',
                  responseDate: r['responseDate'] ?? '',
                ),
              )
              .toList();

      final createdAt = concern['created_at'];
      final createdAtDate =
          createdAt is Timestamp ? createdAt.toDate() : DateTime.now();

      final concernAppointments = await _firestoreServices
          .getAppointmentsForConcern(concern['id'].toString());
      final appointment =
          concernAppointments.isNotEmpty ? concernAppointments.first : null;

      dynamic tempconcren = Consultation(
        id: concern['id'].toString(),
        title: concern["title"].toString(),
        description: concern["description"].toString(),
        date:
            '${createdAtDate.day}/${createdAtDate.month}/${createdAtDate.year}',
        status:
            responses.isNotEmpty
                ? ConsultationStatus.responseReceived
                : ConsultationStatus.awaitingResponse,
        tags: List<String>.from(concern['symptoms'] ?? []),
        doctorResponses: responses,
        appointment: appointment,
      );

      _consultations.add(tempconcren);
    }
    setState(() {});
  }
}

class Consultation {
  final String id;
  final String title;
  final String description;
  final String date;
  final ConsultationStatus status;
  final List<String> tags;
  final List<DoctorResponse> doctorResponses;
  final Map<String, dynamic>? appointment;

  Consultation({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.status,
    required this.tags,
    required this.doctorResponses,
    this.appointment,
  });
}

class DoctorResponse {
  final String doctorName;
  final String doctorSpecialty;
  final String response;
  final String responseDate;

  DoctorResponse({
    required this.doctorName,
    required this.doctorSpecialty,
    required this.response,
    required this.responseDate,
  });
}

class _ConsultationCard extends StatefulWidget {
  final Consultation consultation;
  final bool isSmallScreen;
  final dynamic user;

  const _ConsultationCard({
    required this.consultation,
    required this.isSmallScreen,
    required this.user,
  });

  @override
  State<_ConsultationCard> createState() => _ConsultationCardState();
}

class _ConsultationCardState extends State<_ConsultationCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final consultation = widget.consultation;
    final isSmallScreen = widget.isSmallScreen;

    Color statusColor;
    String statusText;

    switch (consultation.status) {
      case ConsultationStatus.responseReceived:
        statusColor = Colors.green;
        statusText =
            '${consultation.doctorResponses.length} Response${consultation.doctorResponses.length > 1 ? 's' : ''}';
        break;
      case ConsultationStatus.awaitingResponse:
        statusColor = Colors.orange;
        statusText = 'Awaiting Response';
        break;
      case ConsultationStatus.closed:
        statusColor = Colors.grey;
        statusText = 'Closed';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            consultation.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            consultation.description,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                            maxLines: _isExpanded ? null : 2,
                            overflow:
                                _isExpanded ? null : TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (!isSmallScreen) ...[
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                // Tags
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children:
                      consultation.tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF135BEC).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: Color(0xFF135BEC),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 12),
                // Response Count and Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${consultation.doctorResponses.length} Doctor${consultation.doctorResponses.length != 1 ? 's' : ''} Responded',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      'Posted: ${consultation.date}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                if (isSmallScreen) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Expand/Collapse Button
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: TextButton(
              onPressed: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isExpanded
                        ? 'Show Less'
                        : 'View Doctor Responses (${consultation.doctorResponses.length})',
                    style: const TextStyle(
                      color: Color(0xFF135BEC),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: const Color(0xFF135BEC),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
          // Doctor Responses Section
          if (_isExpanded) _buildDoctorResponsesSection(consultation),
          // Appointment action (pay to confirm, or open chat once confirmed)
          if (consultation.appointment != null)
            _buildAppointmentAction(consultation),
        ],
      ),
    );
  }

  Widget _buildAppointmentAction(Consultation consultation) {
    final appointment = consultation.appointment!;
    final bool paid = appointment['paid'] == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: paid ? Colors.blue.shade50 : Colors.amber.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Icon(
            paid ? Icons.chat_bubble_outline : Icons.event_available,
            color: paid ? Colors.blue.shade700 : Colors.amber.shade800,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              paid
                  ? 'Appointment confirmed with Dr. ${appointment['doctorName'] ?? ''}'
                  : 'Dr. ${appointment['doctorName'] ?? ''} proposed an appointment. Pay to confirm.',
              style: TextStyle(
                fontSize: 13,
                color: paid ? Colors.blue.shade900 : Colors.amber.shade900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              if (paid) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => ConsultationChatScreen(
                          user: widget.user,
                          initialAppointmentId: appointment['id'],
                        ),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => PaymentScreen(
                          user: widget.user,
                          appointmentId: appointment['id'],
                          doctorName: appointment['doctorName'] ?? 'Doctor',
                        ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  paid ? Colors.blue.shade700 : const Color(0xFF135BEC),
              foregroundColor: Colors.white,
            ),
            child: Text(paid ? 'Open Chat' : 'Pay Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorResponsesSection(Consultation consultation) {
    if (consultation.doctorResponses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(12),
            bottomRight: Radius.circular(12),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.schedule, color: Colors.orange.shade700, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Waiting for doctor responses. You will be notified when doctors review your concern.',
                style: TextStyle(color: Colors.orange.shade700, fontSize: 14),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medical_services,
                color: Colors.green.shade700,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Doctor Responses (${consultation.doctorResponses.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children:
                consultation.doctorResponses.asMap().entries.map((entry) {
                  final index = entry.key;
                  final response = entry.value;
                  return Container(
                    margin: EdgeInsets.only(top: index > 0 ? 16 : 0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Doctor Info
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.green.shade100,
                              child: Icon(
                                Icons.person,
                                color: Colors.green.shade700,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    response.doctorName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    response.doctorSpecialty,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              response.responseDate,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Response Text
                        Text(
                          response.response,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade800,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }
}
