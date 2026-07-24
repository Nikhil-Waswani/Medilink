// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:medilink/Dashboard.dart';
import 'package:medilink/DoctorDashboard.dart';
import 'package:medilink/services/firestore.dart';

String? userEmail;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  FirestoreServices firestoreServices = FirestoreServices();
  bool _isLoginSelected = true;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _specializationController =
      TextEditingController();
  final TextEditingController _licenseNumberController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();

  String _selectedUserType = 'patient'; // 'patient' or 'doctor'
  String? _selectedGender;
  String? _selectedSpecialization;
  DateTime? _selectedDate;

  // Color definitions matching the HTML
  final Color primaryColor = const Color(0xFF3A86FF);
  final Color backgroundLight = const Color(0xFFF9FAFB);
  final Color backgroundDark = const Color(0xFF101622);
  final Color textLight = const Color(0xFF333333);
  final Color textDark = const Color(0xFFF9FAFB);
  final Color borderLight = const Color(0xFFCFD7E7);
  final Color borderDark = const Color(0xFF334155);
  final Color surfaceLight = Colors.white;
  final Color surfaceDark = const Color(0xFF1E293B);

  // Specializations for doctors
  final List<String> specializations = [
    'Cardiology',
    'Dermatology',
    'Neurology',
    'Pediatrics',
    'Orthopedics',
    'Gynecology',
    'Psychiatry',
    'Dentistry',
    'Ophthalmology',
    'General Medicine',
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isLargeScreen = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      body: Row(
        children: [
          // Left Branding Panel - Hidden on mobile
          if (isLargeScreen) Expanded(child: _buildLeftPanel()),
          // Right Forms Panel
          Expanded(child: _buildRightPanel(isDark)),
        ],
      ),
    );
  }

  Widget _buildLeftPanel() {
    return Stack(
      children: [
        // Background Image
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuAcJaiGGKpNenLQVnQqHxgH9zs3l-moduMB6XROsPmuXlK4RSWv6wC0PkFy6YBjw8DBLUIiuqCQwGC-bfqCEpuTZ4gMEHlENpFqAnn8iwhz5R_NYD7DNsh430PooW4XnWq8P5ThOz6RAihBsEIoZF9oRANn12jmVqVVBrvLw7Z9o6qlPAfA5oEKYrDqauCFGhZbczPTlgdi7XC983-IMD9hM71mCgsrTYA0yPWHBPf07xo66AFRi8doakvEo4Gs_6kAhK0H1Y8RiC4-',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // Overlay
        Container(color: primaryColor.withOpacity(0.7)),
        // Content
        Container(
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo and Title
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.add_circle_outline,
                      color: primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'MediLink',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Manrope',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Main Heading
              Text(
                'Your Health, Connected.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                  fontFamily: 'Manrope',
                ),
              ),
              const SizedBox(height: 16),
              // Subtitle
              Text(
                'Access professional medical consultations from the comfort of your home.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 18,
                  fontWeight: FontWeight.w300,
                  fontFamily: 'Manrope',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRightPanel(bool isDark) {
    return Container(
      color: isDark ? surfaceDark : surfaceLight,
      padding: const EdgeInsets.all(24),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tabs
                _buildTabs(isDark),
                const SizedBox(height: 16),
                // Forms
                if (_isLoginSelected) _buildLoginForm(isDark),
                if (!_isLoginSelected) _buildSignupForm(isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildTabItem(
                  text: 'Login',
                  isSelected: _isLoginSelected,
                  onTap:
                      () => setState(() {
                        _isLoginSelected = true;
                        _controllerNullText();
                      }),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: _buildTabItem(
                  text: 'Sign Up',
                  isSelected: !_isLoginSelected,
                  onTap:
                      () => setState(() {
                        _isLoginSelected = false;
                        _emailController.clear();
                        _passwordController.clear();
                      }),
                  isDark: isDark,
                ),
              ),
            ],
          ),
          // Tab underline
          Container(
            height: 3,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: isDark ? borderDark : borderLight),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? primaryColor : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color:
                isSelected
                    ? primaryColor
                    : (isDark
                        ? textDark.withOpacity(0.6)
                        : textLight.withOpacity(0.6)),
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.015,
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome Back Title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Welcome Back',
            style: TextStyle(
              color: isDark ? textDark : textLight,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Email Field
        _buildFormField(
          label: 'Email Address',
          hintText: 'Enter your email',
          controller: _emailController,
          isDark: isDark,
          isPassword: false,
        ),
        const SizedBox(height: 16),
        // Password Field
        _buildFormField(
          label: 'Password',
          hintText: 'Enter your password',
          controller: _passwordController,
          isDark: isDark,
          isPassword: true,
        ),
        /*   const SizedBox(height: 8),
        // Forgot Password Link
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                // Handle forgot password
              },
              child: Text(
                'Forgot Password?',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ), */
        const SizedBox(height: 24),
        // Login Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                _handleLogin();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Login',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Manrope',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignupForm(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Create Account Title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Create Account',
            style: TextStyle(
              color: isDark ? textDark : textLight,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // User Type Selection
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'I am a:',
                style: TextStyle(
                  color: isDark ? textDark : textLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildUserTypeCard(
                      title: 'Patient',
                      subtitle: 'Book appointments',
                      icon: Icons.person_outline,
                      isSelected: _selectedUserType == 'patient',
                      onTap:
                          () => setState(() => _selectedUserType = 'patient'),
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildUserTypeCard(
                      title: 'Doctor',
                      subtitle: 'Provide consultations',
                      icon: Icons.medical_services_outlined,
                      isSelected: _selectedUserType == 'doctor',
                      onTap: () => setState(() => _selectedUserType = 'doctor'),
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Common Fields
        _buildFormField(
          label: 'Full Name',
          hintText: 'Enter your full name',
          controller: _fullNameController,
          isDark: isDark,
          isPassword: false,
        ),
        const SizedBox(height: 16),
        _buildFormField(
          label: 'Email Address',
          hintText: 'Enter your email',
          controller: _emailController,
          isDark: isDark,
          isPassword: false,
        ),
        const SizedBox(height: 16),
        _buildFormField(
          label: 'Phone Number',
          hintText: 'Enter your phone number',
          controller: _phoneController,
          isDark: isDark,
          isPassword: false,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),

        // Date of Birth Field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Date of Birth',
                style: TextStyle(
                  color: isDark ? textDark : textLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _selectDate,
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? borderDark : borderLight,
                    ),
                    color: isDark ? backgroundDark : backgroundLight,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedDate == null
                              ? 'Select your date of birth'
                              : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                          style: TextStyle(
                            color:
                                _selectedDate == null
                                    ? (isDark
                                        ? textDark.withOpacity(0.5)
                                        : textLight.withOpacity(0.5))
                                    : (isDark ? textDark : textLight),
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.calendar_today,
                        color:
                            isDark
                                ? textDark.withOpacity(0.6)
                                : textLight.withOpacity(0.6),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Gender Selection
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gender',
                style: TextStyle(
                  color: isDark ? textDark : textLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildGenderOption(
                      'Male',
                      _selectedGender == 'Male',
                      isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildGenderOption(
                      'Female',
                      _selectedGender == 'Female',
                      isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildGenderOption(
                      'Other',
                      _selectedGender == 'Other',
                      isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Doctor Specific Fields
        if (_selectedUserType == 'doctor') ...[
          _buildFormField(
            label: 'License Number',
            hintText: 'Enter your medical license number',
            controller: _licenseNumberController,
            isDark: isDark,
            isPassword: false,
          ),
          const SizedBox(height: 16),

          // Specialization Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Specialization',
                  style: TextStyle(
                    color: isDark ? textDark : textLight,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? borderDark : borderLight,
                    ),
                    color: isDark ? backgroundDark : backgroundLight,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSpecialization,
                      isExpanded: true,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color:
                            isDark
                                ? textDark.withOpacity(0.6)
                                : textLight.withOpacity(0.6),
                      ),
                      hint: Text(
                        'Select your specialization',
                        style: TextStyle(
                          color:
                              isDark
                                  ? textDark.withOpacity(0.5)
                                  : textLight.withOpacity(0.5),
                          fontSize: 16,
                        ),
                      ),
                      items:
                          specializations.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                value,
                                style: TextStyle(
                                  color: isDark ? textDark : textLight,
                                  fontSize: 16,
                                ),
                              ),
                            );
                          }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedSpecialization = newValue;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Password Fields
        _buildFormField(
          label: 'Password',
          hintText: 'Create a password',
          controller: _passwordController,
          isDark: isDark,
          isPassword: true,
        ),
        const SizedBox(height: 16),
        _buildFormField(
          label: 'Confirm Password',
          hintText: 'Confirm your password',
          controller: _confirmPasswordController,
          isDark: isDark,
          isPassword: true,
        ),
        const SizedBox(height: 24),

        // Terms and Conditions
        /*  Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'I agree to the ',
                        style: TextStyle(
                          color:
                              isDark
                                  ? textDark.withOpacity(0.8)
                                  : textLight.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      TextSpan(
                        text: 'Terms of Service',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: ' and ',
                        style: TextStyle(
                          color:
                              isDark
                                  ? textDark.withOpacity(0.8)
                                  : textLight.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24), */

        // Sign Up Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                _handleSignup();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Manrope',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Already have account
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account? ',
                style: TextStyle(
                  color:
                      isDark
                          ? textDark.withOpacity(0.8)
                          : textLight.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
              GestureDetector(
                onTap:
                    () => setState(() {
                      _controllerNullText();
                      _isLoginSelected = true;
                    }),
                child: Text(
                  'Login',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserTypeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? primaryColor : (isDark ? borderDark : borderLight),
            width: isSelected ? 2 : 1,
          ),
          color:
              isSelected
                  ? primaryColor.withOpacity(0.1)
                  : (isDark ? backgroundDark : backgroundLight),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color:
                  isSelected
                      ? primaryColor
                      : (isDark
                          ? textDark.withOpacity(0.6)
                          : textLight.withOpacity(0.6)),
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color:
                    isSelected ? primaryColor : (isDark ? textDark : textLight),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color:
                    isSelected
                        ? primaryColor.withOpacity(0.8)
                        : (isDark
                            ? textDark.withOpacity(0.6)
                            : textLight.withOpacity(0.6)),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption(String gender, bool isSelected, bool isDark) {
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = gender),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isSelected ? primaryColor : (isDark ? borderDark : borderLight),
            width: isSelected ? 2 : 1,
          ),
          color:
              isSelected
                  ? primaryColor.withOpacity(0.1)
                  : (isDark ? backgroundDark : backgroundLight),
        ),
        child: Center(
          child: Text(
            gender,
            style: TextStyle(
              color:
                  isSelected ? primaryColor : (isDark ? textDark : textLight),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required String hintText,
    required TextEditingController controller,
    required bool isDark,
    required bool isPassword,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isDark ? textDark : textLight,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? borderDark : borderLight),
              color: isDark ? backgroundDark : backgroundLight,
            ),
            child: TextField(
              controller: controller,
              obscureText: isPassword,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  color:
                      isDark
                          ? textDark.withOpacity(0.5)
                          : textLight.withOpacity(0.5),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 15,
                ),
                suffixIcon:
                    isPassword
                        ? Icon(
                          Icons.lock_outline,
                          color:
                              isDark
                                  ? textDark.withOpacity(0.6)
                                  : textLight.withOpacity(0.6),
                          size: 20,
                        )
                        : null,
              ),
              style: TextStyle(
                color: isDark ? textDark : textLight,
                fontSize: 16,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _handleLogin() async {
    // Login logic here

    userEmail = _emailController.text;
    List user = await firestoreServices.loginUser(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (user[0]) {
      setState(() {
        if (user[1]['userType'] == 'patient') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardScreen(user),
            ),
            (Route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => DoctorDashboardScreen(user)),
            (Route) => false,
          );
        }
      });
    }
  }

  void _handleSignup() {
    print("Acoount Created");

    setState(() {
      firestoreServices.signupUser(
        email: _emailController.text,
        password: _passwordController.text,
        fullName: _fullNameController.text,
        phone: _phoneController.text,
        dateOfBirth:
            "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
        gender: _selectedGender!,
        userType: _selectedUserType,
        licenseNumber: _licenseNumberController.text,
        specialization: _selectedSpecialization,
      );
      _controllerNullText();
      _isLoginSelected = true;

      // Navigator.pushAndRemoveUntil(
      //   context,
      //   MaterialPageRoute(builder: (context) => DoctorDashboardScreen()),
      //   (Route) => false,
      // );
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _confirmPasswordController.dispose();
    _specializationController.dispose();
    _licenseNumberController.dispose();
    _phoneController.dispose();
    _dateOfBirthController.dispose();
    super.dispose();
  }

  void _controllerNullText() {
    _emailController.clear();
    _fullNameController.clear();
    _phoneController.clear();
    _dateOfBirthController.clear();
    _selectedGender = null;
    _passwordController.clear();
    _confirmPasswordController.clear();
    _specializationController.clear();
    _licenseNumberController.clear();
    _specializationController.clear();
  }
}
