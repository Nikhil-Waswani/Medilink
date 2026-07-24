import 'package:flutter/material.dart';
import 'package:medilink/AllConsultations.dart';
import 'package:medilink/Consultation.dart';
import 'package:medilink/Dashboard.dart';
import 'package:medilink/LoginPage.dart';
import 'package:medilink/services/firestore.dart';

class PostConcernScreen extends StatefulWidget {
  dynamic user;
  PostConcernScreen(dynamic user, {super.key}) {
    this.user = user;
  }

  @override
  State<PostConcernScreen> createState() => _PostConcernScreenState();
}

class _PostConcernScreenState extends State<PostConcernScreen> {
  FirestoreServices _firestoreServices = FirestoreServices();
  bool _isSidebarOpen = false;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _medicationsController = TextEditingController();

  String _selectedCategory = 'general';
  String _selectedUrgency = 'medium';
  bool _isAnonymous = false;
  List<String> _selectedSymptoms = [];

  final List<String> _symptomOptions = [
    'Headache',
    'Fever',
    'Cough',
    'Fatigue',
    'Nausea',
    'Dizziness',
    'Chest Pain',
    'Shortness of Breath',
    'Joint Pain',
    'Skin Rash',
    'Abdominal Pain',
    'Back Pain',
  ];

  final List<Map<String, dynamic>> _recentConcerns = [
    {
      'title': 'Persistent Headache',
      'category': 'Neurology',
      'date': '2023-10-25',
      'status': 'Under Review',
    },
    {
      'title': 'Skin Rash Follow-up',
      'category': 'Dermatology',
      'date': '2023-10-22',
      'status': 'Doctor Responded',
    },
    {
      'title': 'General Checkup',
      'category': 'General Medicine',
      'date': '2023-09-15',
      'status': 'Completed',
    },
  ];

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
                        isActive: false,
                        isSmallScreen: isSmallScreen,
                        actionPage: DashboardScreen(widget.user),
                      ),
                      _buildNavItem(
                        icon: Icons.add_circle_outline,
                        title: 'Post a Concern',
                        isActive: true,
                        isSmallScreen: isSmallScreen,
                        actionPage: PostConcernScreen(widget.user),
                      ),
                      _buildNavItem(
                        icon: Icons.description_outlined,
                        title: 'My Consultations  ',
                        isSmallScreen: isSmallScreen,
                        actionPage: MyConsultationsScreen(widget.user),
                      ),
                      GestureDetector(
                        child: Row(
                          children: [
                            SizedBox(width: 10),

                            Icon(
                              Icons.chat_outlined,
                              size: isSmallScreen ? 18 : 20,
                            ),
                            SizedBox(width: 15),
                            Text("Chat"),
                          ],
                        ),
                        onTap: () {
                          setState(() {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => ConsultationChatScreen(
                                      user: widget.user,
                                    ),
                              ),
                            );
                          });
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
          _buildHeader(isSmallScreen, isMediumScreen),
          SizedBox(height: isSmallScreen ? 24 : 32),

          // Main Content Grid
          isSmallScreen
              ? _buildMobileLayout()
              : _buildDesktopLayout(isMediumScreen),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isSmallScreen, bool isMediumScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Post a Health Concern',
          style: TextStyle(
            fontSize: isSmallScreen ? 28 : 36,
            fontWeight: FontWeight.w900,
            color: Colors.black87,
            letterSpacing: -0.033,
          ),
        ),
        SizedBox(height: isSmallScreen ? 8 : 12),
        Text(
          'Describe your symptoms and concerns in detail to get the best medical advice.',
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Concern Form
        _buildConcernForm(),
        SizedBox(height: 24),
        // Recent Concerns
        _buildRecentConcernsSection(true),
      ],
    );
  }

  Widget _buildDesktopLayout(bool isMediumScreen) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Concern Form
        Expanded(flex: 2, child: _buildConcernForm()),
        SizedBox(width: 24),
        // Recent Concerns
        Expanded(flex: 1, child: _buildRecentConcernsSection(false)),
      ],
    );
  }

  Widget _buildConcernForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Form Title
          const Text(
            'Describe Your Concern',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Please provide detailed information about your health concern.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // Concern Title
          _buildFormField(
            label: 'Concern Title *',
            hintText: 'e.g., Persistent Headache for 3 days',
            controller: _titleController,
          ),
          const SizedBox(height: 20),

          // Category Selection
          _buildCategoryDropdown(),
          const SizedBox(height: 20),

          // Description
          _buildDescriptionField(),
          const SizedBox(height: 20),

          // Symptoms
          _buildSymptomsSection(),
          const SizedBox(height: 20),

          // Duration
          _buildFormField(
            label: 'Duration of Symptoms',
            hintText: 'e.g., 3 days, 2 weeks, 1 month',
            controller: _durationController,
          ),
          const SizedBox(height: 20),

          // Current Medications
          _buildFormField(
            label: 'Current Medications (if any)',
            hintText: 'List any medications you are currently taking',
            controller: _medicationsController,
          ),
          const SizedBox(height: 20),

          // Urgency Level
          _buildUrgencySection(),
          const SizedBox(height: 20),

          // Anonymous Mode
          _buildAnonymousSection(),
          const SizedBox(height: 20),

          // Submit Button
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required String hintText,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Medical Category *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              items: const [
                DropdownMenuItem(
                  value: 'general',
                  child: Text('General Medicine'),
                ),
                DropdownMenuItem(
                  value: 'cardiology',
                  child: Text('Cardiology'),
                ),
                DropdownMenuItem(value: 'neurology', child: Text('Neurology')),
                DropdownMenuItem(
                  value: 'dermatology',
                  child: Text('Dermatology'),
                ),
                DropdownMenuItem(
                  value: 'gastroenterology',
                  child: Text('Gastroenterology'),
                ),
                DropdownMenuItem(
                  value: 'orthopedics',
                  child: Text('Orthopedics'),
                ),
                DropdownMenuItem(
                  value: 'pediatrics',
                  child: Text('Pediatrics'),
                ),
                DropdownMenuItem(
                  value: 'psychiatry',
                  child: Text('Psychiatry'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detailed Description *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 120,
          child: TextField(
            controller: _descriptionController,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            decoration: InputDecoration(
              hintText:
                  'Describe your symptoms, when they started, what makes them better or worse, and any other relevant details...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSymptomsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Symptoms',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select all that apply to your condition',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              _symptomOptions.map((symptom) {
                final isSelected = _selectedSymptoms.contains(symptom);
                return FilterChip(
                  label: Text(symptom),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedSymptoms.add(symptom);
                      } else {
                        _selectedSymptoms.remove(symptom);
                      }
                    });
                  },
                  selectedColor: const Color(0xFF135BEC).withOpacity(0.2),
                  checkmarkColor: const Color(0xFF135BEC),
                  labelStyle: TextStyle(
                    color:
                        isSelected ? const Color(0xFF135BEC) : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildUrgencySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Urgency Level',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'How urgent is your medical concern?',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildUrgencyOption('Low', 'Non-urgent', Icons.low_priority, 'low'),
            const SizedBox(width: 12),
            _buildUrgencyOption(
              'Medium',
              'Moderate',
              Icons.warning_amber,
              'medium',
            ),
            const SizedBox(width: 12),
            _buildUrgencyOption('High', 'Emergency', Icons.error, 'high'),
          ],
        ),
      ],
    );
  }

  Widget _buildUrgencyOption(
    String title,
    String subtitle,
    IconData icon,
    String value,
  ) {
    final isSelected = _selectedUrgency == value;
    Color color;
    switch (value) {
      case 'low':
        color = Colors.green;
        break;
      case 'medium':
        color = Colors.orange;
        break;
      case 'high':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedUrgency = value;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : Colors.grey, size: 24),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? color : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? color : Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnonymousSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.visibility_off_outlined, color: Colors.grey.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Post Anonymously',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Doctors will see your concern without your name attached.',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Switch(
            value: _isAnonymous,
            activeColor: const Color(0xFF135BEC),
            onChanged: (value) {
              setState(() {
                _isAnonymous = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _submitConcern,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF135BEC),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text(
          'Submit Concern',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildRecentConcernsSection(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Concerns',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          ..._recentConcerns.map(
            (concern) => _buildRecentConcernItem(concern, isMobile),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentConcernItem(Map<String, dynamic> concern, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            concern['title'],
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${concern['category']} • ${concern['date']}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(concern['status']).withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              concern['status'],
              style: TextStyle(
                fontSize: 12,
                color: _getStatusColor(concern['status']),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'under review':
        return Colors.orange;
      case 'doctor responded':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    bool isActive = false,
    required bool isSmallScreen,
    dynamic actionPage,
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
        onTap: () {
          setState(() {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => actionPage),
            );
          });
        },
      ),
    );
  }

  void _submitConcern() {
    if (_titleController.text.isEmpty || _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _firestoreServices.uploadConcern(
      // patientName: ,
      title: _titleController.text,
      category: _selectedCategory,
      description: _descriptionController.text,
      symptoms: _selectedSymptoms.toList(),
      duration: _durationController.text,
      medications: _medicationsController.text,
      urgency: _selectedUrgency,
      isAnonymous: _isAnonymous,
    );

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your concern has been submitted successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    // Clear form
    _titleController.clear();
    _descriptionController.clear();
    _durationController.clear();
    _medicationsController.clear();
    _selectedSymptoms.clear();
    _selectedCategory = 'general';
    _selectedUrgency = 'medium';
    _isAnonymous = false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _symptomsController.dispose();
    _durationController.dispose();
    _medicationsController.dispose();
    super.dispose();
  }

  void displaySymptom() {
    print(_selectedSymptoms);
  }
}
