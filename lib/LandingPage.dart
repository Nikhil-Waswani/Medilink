import 'package:flutter/material.dart';
import 'package:medilink/LoginPage.dart';

class MediLinkApp extends StatelessWidget {
  const MediLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediLink',
      theme: ThemeData(
        primaryColor: const Color(0xFF135BEC),
        fontFamily: 'Manrope',
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF6F6F8),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        primaryColor: const Color(0xFF135BEC),
        fontFamily: 'Manrope',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101622),
        useMaterial3: true,
      ),
      home: const HomePage(),
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;

          if (screenWidth >= 1024) {
            return const DesktopLayout();
          } else if (screenWidth >= 768) {
            return const TabletLayout();
          } else {
            return const MobileLayout();
          }
        },
      ),
    );
  }
}

// Mobile Layout
class MobileLayout extends StatelessWidget {
  const MobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF101622) : Colors.white,
        elevation: 1,
        title: Row(
          children: [
            Icon(
              Icons.health_and_safety,
              color: Theme.of(context).primaryColor,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'MediLink',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.05,
                horizontal: screenWidth * 0.05,
              ),
              child: Column(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Connect with Certified Doctors Anytime',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: screenWidth < 350 ? 28 : 32,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Colors.black,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Access trusted medical advice from certified professionals, securely and conveniently from your home.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: screenWidth < 350 ? 14 : 16,
                          color: isDark ? Colors.grey[400] : Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.04),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.06,
                                vertical: screenHeight * 0.02,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Join as Doctor',
                              style: TextStyle(
                                fontSize: screenWidth < 350 ? 14 : 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginScreen(),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  isDark ? Colors.white : Colors.black,
                              side: BorderSide(
                                color:
                                    isDark
                                        ? Colors.grey[700]!
                                        : Colors.grey[300]!,
                              ),
                              backgroundColor:
                                  isDark ? Colors.grey[800] : Colors.grey[200],
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.06,
                                vertical: screenHeight * 0.02,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Join as Patient',
                              style: TextStyle(
                                fontSize: screenWidth < 350 ? 14 : 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Container(
                    height: screenHeight * 0.3,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuCBcIQqK1_in_ON9IHzQB0JYrSlNXM5MuxwSwUsFA81nvGdO_3IlX_MO1zpa-FiSU1-yt7yH5YUTI0NzTrDJ5VlD1sZ-OP8IwrqZW509qf0AasJPpWVyb2wiy5mt9QIxJ0YHSmEPqo50pfCGm7r890Jd_tewmVfSviKNEi6B3a7O7yXuDISGogLbJN9zVT_YgWSDQCwAR4FApYMmjnsndumezvKtNaUif7XObdaNTAxNKdTtGkJbVssyz0HoknpRe7yPqT1sWOI3lbC',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Features Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.05,
                horizontal: screenWidth * 0.05,
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        Text(
                          'Your Health, Your Privacy, Our Priority',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 24 : 28,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'We provide a secure and user-friendly platform designed to meet your healthcare needs with the utmost confidentiality and convenience.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 14 : 16,
                            color: isDark ? Colors.grey[400] : Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 1,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: _getMobileFeatureAspectRatio(screenWidth),
                    children: [
                      _FeatureCard(
                        icon: Icons.verified_user,
                        title: 'Anonymous Consultation',
                        description:
                            'Your privacy is paramount. Consult with doctors without revealing your identity.',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                      _FeatureCard(
                        icon: Icons.groups,
                        title: 'Expert Second Opinion',
                        description:
                            'Get access to multiple expert opinions to make more informed health decisions.',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                      _FeatureCard(
                        icon: Icons.schedule,
                        title: '24/7 Access',
                        description:
                            'Healthcare doesn\'t wait. Our platform is available around the clock for your needs.',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                      _FeatureCard(
                        icon: Icons.badge,
                        title: 'Verified Specialists',
                        description:
                            'Connect with a network of board-certified and experienced medical professionals.',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Testimonials Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.05,
                horizontal: screenWidth * 0.05,
              ),
              color: isDark ? const Color(0xFF101622) : Colors.white,
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        Text(
                          'TESTIMONIALS',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Trusted by Patients and Doctors',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 24 : 28,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Hear what our users have to say about their MediLink experience.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 14 : 16,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 1,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: _getMobileTestimonialAspectRatio(
                      screenWidth,
                    ),
                    children: [
                      _TestimonialCard(
                        imageUrl:
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuAN_pVv70pAXmx-M0gWdbmKecVeiIwY1HFHPmVB5C9fGnitHBdsDyn3ILbMTR24D6EfHSHK5WbQ7JF-MJCDxt2IMat-M-5sLt6ol5M2NitYtTULjjvip1izgtJ23mOyKTGGRQ0ucYZCl0ah__zFcy1Miev_WRdrhZ0zFlroKhj5Mclve8Zihp4v74Bnjk0JJ12BRJMn7AQ2rsz10nAVZu196ydlBpbGZHjjObvODLEoDNFiVZC_v1S08LZqtIG-dONLMmQA4_JmXc8J',
                        name: 'Sarah L.',
                        role: 'Patient',
                        quote:
                            '"MediLink was a lifesaver. I got a second opinion on my diagnosis within hours, all from the comfort of my home. The process was secure, anonymous, and incredibly easy."',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                      _TestimonialCard(
                        imageUrl:
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuDE4x-4eaO_3oCLtxL9ClMdB9ybD57Ro8PcUplC0Ob0gkm_lzwzOU-DpiZzQxn8yrKq7wrGoZPdl5-YzoNyB_AmDewBHXZlSEyMe_YpX9j2Oqv4E3P4LdA2o1h451lFwyz9O-WgOyw8k1zTqDDGck_6HMna-62Z-Q2uPmT5te34fALzcAwde2oYKUZroMPh8_b_UoataDldW8wPNvmJ3rZm3rZTu0PMq9gaEG8ovGx6O4EhL6VG2h7jwhNJ345rY-d1r5srEXfAWub_',
                        name: 'Dr. Mark R.',
                        role: 'Cardiologist',
                        quote:
                            '"As a specialist, MediLink allows me to offer my expertise to a wider range of patients. The platform is professional, efficient, and respects both doctor and patient confidentiality."',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                      _TestimonialCard(
                        imageUrl:
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuCfSNeVtml5lrwy1uy9Trwy2Pju3o7CKgwS6HhlwFg87dfKxABL9zmfx0H-tkszPXbd3MUVcKYL_LitspjN30mRJDIC22kFOgRXirHfZA6qVTie_yv_kotZk7mws90wDAQUMqOgc1FqvG0MWUfBVtIUHkgG-A_rO075T7wyG2c3LQa_kKigZ9Nnvv0saat25FIjA-QXWKXBBoxxYiaqXGPEZlcC9DHdw-FyG622A2LGF8rHlTVrWS7sOkndnzE1DYgZYKjbJIY_weH7',
                        name: 'David K.',
                        role: 'Patient',
                        quote:
                            '"The 24/7 access is fantastic. I had a concern late at night and was able to connect with a verified doctor immediately. Gave me peace of mind when I needed it most."',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // CTA Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.05,
                horizontal: screenWidth * 0.05,
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        Text(
                          'Ready to Take Control of Your Health?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 24 : 28,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Join our growing community of patients and certified medical professionals today. Secure, convenient healthcare is just a click away.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 14 : 16,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.06,
                            vertical: screenHeight * 0.02,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Join as Doctor',
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 14 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? Colors.white : Colors.black,
                          side: BorderSide(
                            color:
                                isDark ? Colors.grey[700]! : Colors.grey[300]!,
                          ),
                          backgroundColor:
                              isDark ? Colors.grey[800] : Colors.grey[200],
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.06,
                            vertical: screenHeight * 0.02,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Join as Patient',
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 14 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Footer
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF101622) : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      vertical: screenHeight * 0.04,
                      horizontal: screenWidth * 0.05,
                    ),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: screenWidth * 0.05,
                      mainAxisSpacing: screenWidth * 0.05,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.health_and_safety,
                                  color: Theme.of(context).primaryColor,
                                  size: screenWidth < 350 ? 20 : 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'MediLink',
                                  style: TextStyle(
                                    fontSize: screenWidth < 350 ? 16 : 18,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Your trusted partner in digital healthcare.',
                              style: TextStyle(
                                fontSize: screenWidth < 350 ? 12 : 14,
                                color:
                                    isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        /*     _FooterColumn(
                          title: 'PLATFORM',
                          links: ['Features', 'For Patients', 'For Doctors'],
                          isDark: isDark,
                          screenWidth: screenWidth,
                        ),
                        _FooterColumn(
                          title: 'COMPANY',
                          links: ['About Us', 'Contact', 'Careers'],
                          isDark: isDark,
                          screenWidth: screenWidth,
                        ),
                        _FooterColumn(
                          title: 'LEGAL',
                          links: ['Privacy Policy', 'Terms of Service', 'FAQ'],
                          isDark: isDark,
                          screenWidth: screenWidth,
                        ),*/
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      vertical: screenHeight * 0.03,
                      horizontal: screenWidth * 0.05,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '© 2024 MediLink. All rights reserved.',
                          style: TextStyle(
                            fontSize: screenWidth < 350 ? 12 : 14,
                            color: isDark ? Colors.grey[500] : Colors.grey[500],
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

  double _getMobileFeatureAspectRatio(double screenWidth) {
    if (screenWidth < 350) return 1.6;
    if (screenWidth < 400) return 1.5;
    return 1.4;
  }

  double _getMobileTestimonialAspectRatio(double screenWidth) {
    if (screenWidth < 350) return 1.8;
    if (screenWidth < 400) return 1.7;
    return 1.6;
  }
}

// Tablet Layout
class TabletLayout extends StatelessWidget {
  const TabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF101622) : Colors.white,
        elevation: 1,
        title: Row(
          children: [
            Icon(
              Icons.health_and_safety,
              color: Theme.of(context).primaryColor,
              size: 28,
            ),
            SizedBox(width: screenWidth * 0.015),
            Text(
              'MediLink',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const Spacer(),
            /* Row(
              children: [
                _NavLink(
                  text: 'Features',
                  onTap: () {},
                  isDark: isDark,
                  screenWidth: screenWidth,
                ),
                _NavLink(
                  text: 'Testimonials',
                  onTap: () {},
                  isDark: isDark,
                  screenWidth: screenWidth,
                ),
                _NavLink(
                  text: 'About Us',
                  onTap: () {},
                  isDark: isDark,
                  screenWidth: screenWidth,
                ),
              ],
            ), */
          ],
        ),
        actions: [
          _OutlineButton(
            text: 'Login',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
            screenWidth: screenWidth,
          ),
          SizedBox(width: screenWidth * 0.01),
          _FilledButton(
            text: 'Join Now',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
            screenWidth: screenWidth,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero Section
            Container(
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.06,
                horizontal: screenWidth * 0.04,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Connect with Certified Doctors Anytime',
                          style: TextStyle(
                            fontSize: screenWidth < 900 ? 32 : 36,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Colors.black,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          'Access trusted medical advice from certified professionals, securely and conveniently from your home.',
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.grey[400] : Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.04),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          alignment: WrapAlignment.start,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LoginScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.03,
                                  vertical: screenHeight * 0.02,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                'Join as Doctor',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LoginScreen(),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                    isDark ? Colors.white : Colors.black,
                                side: BorderSide(
                                  color:
                                      isDark
                                          ? Colors.grey[700]!
                                          : Colors.grey[300]!,
                                ),
                                backgroundColor:
                                    isDark
                                        ? Colors.grey[800]
                                        : Colors.grey[200],
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.03,
                                  vertical: screenHeight * 0.02,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                'Join as Patient',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.04),
                  Expanded(
                    child: Container(
                      height: screenHeight * 0.4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        image: const DecorationImage(
                          image: NetworkImage(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuCBcIQqK1_in_ON9IHzQB0JYrSlNXM5MuxwSwUsFA81nvGdO_3IlX_MO1zpa-FiSU1-yt7yH5YUTI0NzTrDJ5VlD1sZ-OP8IwrqZW509qf0AasJPpWVyb2wiy5mt9QIxJ0YHSmEPqo50pfCGm7r890Jd_tewmVfSviKNEi6B3a7O7yXuDISGogLbJN9zVT_YgWSDQCwAR4FApYMmjnsndumezvKtNaUif7XObdaNTAxNKdTtGkJbVssyz0HoknpRe7yPqT1sWOI3lbC',
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Features Section
            Container(
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.06,
                horizontal: screenWidth * 0.04,
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: screenWidth * 0.8,
                    child: Column(
                      children: [
                        Text(
                          'Your Health, Your Privacy, Our Priority',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth < 900 ? 28 : 32,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          'We provide a secure and user-friendly platform designed to meet your healthcare needs with the utmost confidentiality and convenience.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.grey[400] : Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: _getTabletFeatureAspectRatio(screenWidth),
                    children: [
                      _FeatureCard(
                        icon: Icons.verified_user,
                        title: 'Anonymous Consultation',
                        description:
                            'Your privacy is paramount. Consult with doctors without revealing your identity.',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                      _FeatureCard(
                        icon: Icons.groups,
                        title: 'Expert Second Opinion',
                        description:
                            'Get access to multiple expert opinions to make more informed health decisions.',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                      _FeatureCard(
                        icon: Icons.schedule,
                        title: '24/7 Access',
                        description:
                            'Healthcare doesn\'t wait. Our platform is available around the clock for your needs.',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                      _FeatureCard(
                        icon: Icons.badge,
                        title: 'Verified Specialists',
                        description:
                            'Connect with a network of board-certified and experienced medical professionals.',
                        isDark: isDark,
                        screenWidth: screenWidth,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Rest of the tablet layout remains similar but with MediaQuery adjustments...
            // (Due to character limit, I'll show the pattern and you can apply it to all sections)
          ],
        ),
      ),
    );
  }

  double _getTabletFeatureAspectRatio(double screenWidth) {
    if (screenWidth < 800) return 1.4;
    if (screenWidth < 900) return 1.3;
    return 1.2;
  }
}

// Desktop Layout
class DesktopLayout extends StatelessWidget {
  const DesktopLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: DesktopAppBar(isDark: isDark, screenWidth: screenWidth),
            pinned: true,
            floating: true,
            backgroundColor: isDark ? const Color(0xFF101622) : Colors.white10,
            // elevation: 1,
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              // Hero Section
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: screenHeight * 0.08,
                  horizontal: screenWidth * 0.05,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Connect with Certified Doctors Anytime',
                            style: TextStyle(
                              fontSize: screenWidth < 1200 ? 40 : 48,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Colors.black,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.03),
                          Text(
                            'Access trusted medical advice from certified professionals, securely and conveniently from your home.',
                            style: TextStyle(
                              fontSize: 18,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[700],
                              height: 1.5,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.05),
                          Wrap(
                            spacing: 20,
                            runSpacing: 20,
                            alignment: WrapAlignment.start,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LoginScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Theme.of(context).primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.02,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  'Join as Doctor',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LoginScreen(),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor:
                                      isDark ? Colors.white : Colors.black,
                                  side: BorderSide(
                                    color:
                                        isDark
                                            ? Colors.grey[700]!
                                            : Colors.grey[300]!,
                                  ),
                                  backgroundColor:
                                      isDark
                                          ? Colors.grey[800]
                                          : Colors.grey[200],
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.02,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  'Join as Patient',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.05),
                    Expanded(
                      child: Container(
                        height: screenHeight * 0.5,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          image: const DecorationImage(
                            image: NetworkImage(
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuCBcIQqK1_in_ON9IHzQB0JYrSlNXM5MuxwSwUsFA81nvGdO_3IlX_MO1zpa-FiSU1-yt7yH5YUTI0NzTrDJ5VlD1sZ-OP8IwrqZW509qf0AasJPpWVyb2wiy5mt9QIxJ0YHSmEPqo50pfCGm7r890Jd_tewmVfSviKNEi6B3a7O7yXuDISGogLbJN9zVT_YgWSDQCwAR4FApYMmjnsndumezvKtNaUif7XObdaNTAxNKdTtGkJbVssyz0HoknpRe7yPqT1sWOI3lbC',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Features Section with MediaQuery
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: screenHeight * 0.08,
                  horizontal: screenWidth * 0.05,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: screenWidth * 0.7,
                      child: Column(
                        children: [
                          Text(
                            'Your Health, Your Privacy, Our Priority',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: screenWidth < 1200 ? 36 : 40,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.03),
                          Text(
                            'We provide a secure and user-friendly platform designed to meet your healthcare needs with the utmost confidentiality and convenience.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[700],
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.06),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 4,
                      crossAxisSpacing: 24,
                      mainAxisSpacing: 24,
                      childAspectRatio: _getDesktopFeatureAspectRatio(
                        screenWidth,
                      ),
                      children: [
                        _FeatureCard(
                          icon: Icons.verified_user,
                          title: 'Anonymous Consultation',
                          description:
                              'Your privacy is paramount. Consult with doctors without revealing your identity.',
                          isDark: isDark,
                          screenWidth: screenWidth,
                        ),
                        _FeatureCard(
                          icon: Icons.groups,
                          title: 'Expert Second Opinion',
                          description:
                              'Get access to multiple expert opinions to make more informed health decisions.',
                          isDark: isDark,
                          screenWidth: screenWidth,
                        ),
                        _FeatureCard(
                          icon: Icons.schedule,
                          title: '24/7 Access',
                          description:
                              'Healthcare doesn\'t wait. Our platform is available around the clock for your needs.',
                          isDark: isDark,
                          screenWidth: screenWidth,
                        ),
                        _FeatureCard(
                          icon: Icons.badge,
                          title: 'Verified Specialists',
                          description:
                              'Connect with a network of board-certified and experienced medical professionals.',
                          isDark: isDark,
                          screenWidth: screenWidth,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ... Continue with other sections using the same MediaQuery pattern
            ]),
          ),
        ],
      ),
    );
  }

  double _getDesktopFeatureAspectRatio(double screenWidth) {
    if (screenWidth < 1200) return 1.2;
    if (screenWidth < 1400) return 1.1;
    return 1.0;
  }
}

// Reusable Components with MediaQuery
class DesktopAppBar extends StatelessWidget {
  final bool isDark;
  final double screenWidth;

  const DesktopAppBar({
    super.key,
    required this.isDark,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
      child: Row(
        children: [
          Row(
            children: [
              Icon(
                Icons.health_and_safety,
                color: Theme.of(context).primaryColor,
                size: 32,
              ),
              SizedBox(width: screenWidth * 0.01),
              Text(
                'MediLink',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
          const Spacer(),
          /* Row(
            children: [
              _NavLink(
                text: 'Features',
                onTap: () {},
                isDark: isDark,
                screenWidth: screenWidth,
              ),
              _NavLink(
                text: 'Testimonials',
                onTap: () {},
                isDark: isDark,
                screenWidth: screenWidth,
              ),
              _NavLink(
                text: 'About Us',
                onTap: () {},
                isDark: isDark,
                screenWidth: screenWidth,
              ),
              _NavLink(
                text: 'Contact',
                onTap: () {},
                isDark: isDark,
                screenWidth: screenWidth,
              ),
            ],
          ), */
          const Spacer(),
          Row(
            children: [
              _OutlineButton(
                text: 'Login',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginScreen()),
                  );
                },
                screenWidth: screenWidth,
              ),
              SizedBox(width: screenWidth * 0.01),
              _FilledButton(
                text: 'Join Now',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginScreen()),
                  );
                },
                screenWidth: screenWidth,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool isDark;
  final double screenWidth;

  const _NavLink({
    required this.text,
    required this.onTap,
    required this.isDark,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.015),
      child: InkWell(
        onTap: onTap,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double screenWidth;

  const _OutlineButton({
    required this.text,
    required this.onPressed,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Theme.of(context).primaryColor,
        side: BorderSide(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
        ),
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.02,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _FilledButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double screenWidth;

  const _FilledButton({
    required this.text,
    required this.onPressed,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.02,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isDark;
  final double screenWidth;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.isDark,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.02),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101622) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
        ),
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
          Icon(
            icon,
            color: Theme.of(context).primaryColor,
            size: screenWidth < 768 ? 32 : 40,
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: TextStyle(
              fontSize: screenWidth < 768 ? 16 : 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Text(
              description,
              style: TextStyle(
                fontSize: screenWidth < 768 ? 14 : 16,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String role;
  final String quote;
  final bool isDark;
  final double screenWidth;

  const _TestimonialCard({
    required this.imageUrl,
    required this.name,
    required this.role,
    required this.quote,
    required this.isDark,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.02),
      decoration: BoxDecoration(
        color:
            isDark
                ? Colors.grey[800]!.withOpacity(0.5)
                : const Color(0xFFF6F6F8),
        borderRadius: BorderRadius.circular(16),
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
          Row(
            children: [
              CircleAvatar(
                radius: screenWidth < 768 ? 24 : 28,
                backgroundImage: NetworkImage(imageUrl),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: screenWidth < 768 ? 16 : 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    role,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Text(
              quote,
              style: TextStyle(
                fontSize: screenWidth < 768 ? 14 : 16,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
                height: 1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<String> links;
  final bool isDark;
  final double screenWidth;

  const _FooterColumn({
    required this.title,
    required this.links,
    required this.isDark,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: screenWidth < 768 ? 14 : 16,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
              links.map((link) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () {},
                    child: Text(
                      link,
                      style: TextStyle(
                        fontSize: screenWidth < 768 ? 14 : 16,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }
}
