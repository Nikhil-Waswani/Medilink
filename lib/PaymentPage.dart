import 'package:flutter/material.dart';
import 'package:medilink/Consultation.dart';
import 'package:medilink/services/firestore.dart';

class PaymentScreen extends StatefulWidget {
  final String appointmentId;
  final String doctorName;
  final dynamic user;
  final double amount;

  const PaymentScreen({
    required this.appointmentId,
    required this.doctorName,
    required this.user,
    this.amount = 155.00,
    super.key,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expirationController = TextEditingController();
  final TextEditingController _cvcController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _saveCard = false;
  bool _isCreditCardSelected = true;

  // Color definitions
  final Color primaryColor = const Color(0xFF135BEC);
  final Color backgroundLight = const Color(0xFFF6F6F8);
  final Color backgroundDark = const Color(0xFF101622);
  final Color textDark = const Color(0xFF0D121B);
  final Color borderLight = const Color(0xFFE2E8F0);
  final Color borderDark = const Color(0xFF334155);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isLargeScreen = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      backgroundColor: isDark ? backgroundDark : backgroundLight,
      body: Column(
        children: [
          // Top Navigation Bar
          _buildTopNavBar(isDark),
          // Main Content
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Breadcrumbs
                    _buildBreadcrumbs(isDark),
                    const SizedBox(height: 24),
                    // Page Heading
                    _buildPageHeading(isDark),
                    const SizedBox(height: 32),
                    // Main Content Grid
                    _buildContentGrid(isDark, isLargeScreen),
                  ],
                ),
              ),
            ),
          ),
          // Footer
          _buildFooter(isDark),
        ],
      ),
    );
  }

  Widget _buildTopNavBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? backgroundDark : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Logo
          Row(
            children: [
              // Custom icon matching the HTML
              Container(
                width: 24,
                height: 24,
                child: CustomPaint(
                  painter: _MediLinkIconPainter(color: primaryColor),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'MediLink',
                style: TextStyle(
                  color: isDark ? Colors.white : textDark,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.015,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Back Button
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
              foregroundColor: isDark ? Colors.white : textDark,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: Row(
              children: [
                const Icon(Icons.arrow_back, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Back to Appointments',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumbs(bool isDark) {
    return Wrap(
      spacing: 8,
      children: [
        _buildBreadcrumbItem('Appointments', isDark, true),
        _buildBreadcrumbDivider(isDark),
        _buildBreadcrumbItem(widget.doctorName, isDark, true),
        _buildBreadcrumbDivider(isDark),
        _buildBreadcrumbItem('Payment', isDark, false),
      ],
    );
  }

  Widget _buildBreadcrumbItem(String text, bool isDark, bool isLink) {
    return GestureDetector(
      onTap: isLink ? () {} : null,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color:
              isLink
                  ? primaryColor.withOpacity(0.8)
                  : (isDark ? Colors.white : textDark),
        ),
      ),
    );
  }

  Widget _buildBreadcrumbDivider(bool isDark) {
    return Text(
      '/',
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isDark ? const Color(0xFF64748B) : const Color(0xFF6B7280),
      ),
    );
  }

  Widget _buildPageHeading(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Confirm Your Payment',
          style: TextStyle(
            color: isDark ? Colors.white : textDark,
            fontSize: 36,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.033,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Please review your appointment details and complete your payment below.',
          style: TextStyle(
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
            fontSize: 16,
            fontWeight: FontWeight.normal,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildContentGrid(bool isDark, bool isLargeScreen) {
    return isLargeScreen
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column - Order Summary
            Expanded(flex: 2, child: _buildOrderSummary(isDark)),
            const SizedBox(width: 48),
            // Right Column - Payment Form
            Expanded(flex: 3, child: _buildPaymentForm(isDark)),
          ],
        )
        : Column(
          children: [
            // Order Summary
            _buildOrderSummary(isDark),
            const SizedBox(height: 32),
            // Payment Form
            _buildPaymentForm(isDark),
          ],
        );
  }

  Widget _buildOrderSummary(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order Summary',
          style: TextStyle(
            color: isDark ? Colors.white : textDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.015,
          ),
        ),
        const SizedBox(height: 16),
        // Doctor Info Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Doctor Avatar
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  image: const DecorationImage(
                    image: NetworkImage(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuAzHRTUk66dgnYK4C5BUFNA_tfUWbBHWLc3mdUryS0X8TJ4rqQ2Gb5YzidV4J1qntAoQIDNYutN4SmucpVUW-uvdQGhr-D_X7csEDc4kDTZXt4r0uJJqHndIG_u4DAwU4qGlsG6bXpxDwQj5j8p7V93atWF8A-aBxjM-NaPxsuV1taCDbDWadPDw-QeWOheobs73FrWTQlPOxOR4mCDwuxiihg27nMJEtojiFOHkjVe1i6hU2BDLdH39n63QYwtJunxOTEYXQuEmfzX',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.doctorName,
                      style: TextStyle(
                        color: isDark ? Colors.white : textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cardiology',
                      style: TextStyle(
                        color:
                            isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF6B7280),
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '30-Minute Video Consultation',
                      style: TextStyle(
                        color: isDark ? const Color(0xFFCBD5E1) : textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Cost Breakdown Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            children: [
              _buildCostItem('Consultation Fee', '\$150.00', isDark),
              const SizedBox(height: 16),
              _buildCostItem('Platform Fee', '\$5.00', isDark),
              const SizedBox(height: 16),
              Divider(
                color:
                    isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                height: 1,
              ),
              const SizedBox(height: 16),
              _buildTotalItem('Total', '\$155.00', isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCostItem(String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isDark ? const Color(0xFFE2E8F0) : textDark,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalItem(String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white : textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isDark ? Colors.white : textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentForm(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Information',
          style: TextStyle(
            color: isDark ? Colors.white : textDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.015,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            children: [
              // Payment Method Tabs
              _buildPaymentMethodTabs(isDark),
              const SizedBox(height: 24),
              // Payment Form
              _buildPaymentFormFields(isDark),
              const SizedBox(height: 24),
              // Pay Button
              _buildPayButton(),
              const SizedBox(height: 16),
              // Security Info
              _buildSecurityInfo(isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodTabs(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () => setState(() => _isCreditCardSelected = true),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _isCreditCardSelected
                        ? (isDark ? const Color(0xFF334155) : Colors.white)
                        : Colors.transparent,
                foregroundColor:
                    _isCreditCardSelected
                        ? primaryColor
                        : (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF6B7280)),
                elevation: _isCreditCardSelected ? 2 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              child: Text(
                'Credit Card',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Expanded(
            child: ElevatedButton(
              onPressed: () => setState(() => _isCreditCardSelected = false),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    !_isCreditCardSelected
                        ? (isDark ? const Color(0xFF334155) : Colors.white)
                        : Colors.transparent,
                foregroundColor:
                    !_isCreditCardSelected
                        ? primaryColor
                        : (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF6B7280)),
                elevation: !_isCreditCardSelected ? 2 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              child: Text(
                'PayPal',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentFormFields(bool isDark) {
    return Column(
      children: [
        // Card Number
        _buildFormField(
          label: 'Card Number',
          hintText: '0000 0000 0000 0000',
          controller: _cardNumberController,
          isDark: isDark,
          hasIcon: true,
          icon: Icons.credit_card,
        ),
        const SizedBox(height: 16),
        // Expiration and CVC
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                label: 'Expiration Date',
                hintText: 'MM / YY',
                controller: _expirationController,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFormField(
                label: 'CVC',
                hintText: '123',
                controller: _cvcController,
                isDark: isDark,
                hasIcon: true,
                icon: Icons.help_outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Name on Card
        _buildFormField(
          label: 'Name on Card',
          hintText: 'John Doe',
          controller: _nameController,
          isDark: isDark,
        ),
        const SizedBox(height: 16),
        // Save Card Checkbox
        Row(
          children: [
            Checkbox(
              value: _saveCard,
              onChanged: (value) => setState(() => _saveCard = value ?? false),
              activeColor: primaryColor,
              checkColor: Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              'Save card for future use',
              style: TextStyle(
                color:
                    isDark ? const Color(0xFFE2E8F0) : const Color(0xFF374151),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormField({
    required String label,
    required String hintText,
    required TextEditingController controller,
    required bool isDark,
    bool hasIcon = false,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF374151),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 40,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color:
                    isDark ? const Color(0xFF94A3B8) : const Color(0xFF9CA3AF),
              ),
              filled: true,
              fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color:
                      isDark
                          ? const Color(0xFF475569)
                          : const Color(0xFFD1D5DB),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color:
                      isDark
                          ? const Color(0xFF475569)
                          : const Color(0xFFD1D5DB),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              suffixIcon:
                  hasIcon
                      ? Icon(
                        icon,
                        size: 20,
                        color:
                            isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF9CA3AF),
                      )
                      : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            style: TextStyle(
              color: isDark ? Colors.white : textDark,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  bool _isProcessing = false;

  Future<void> _handlePay() async {
    if (_isCreditCardSelected) {
      if (_cardNumberController.text.trim().isEmpty ||
          _expirationController.text.trim().isEmpty ||
          _cvcController.text.trim().isEmpty ||
          _nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in your card details')),
        );
        return;
      }
    }

    setState(() => _isProcessing = true);
    try {
      // This is a simulated payment flow for the purposes of this project —
      // no real card processor is called. It confirms the appointment in
      // Firestore, which is what actually unlocks the consultation chat.
      final firestoreServices = FirestoreServices();
      await firestoreServices.markAppointmentPaid(widget.appointmentId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment successful! Appointment confirmed.'),
          backgroundColor: Color(0xFF10B981),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => ConsultationChatScreen(
                user: widget.user,
                initialAppointmentId: widget.appointmentId,
              ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Widget _buildPayButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _isProcessing ? null : _handlePay,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        child:
            _isProcessing
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Pay & Confirm Appointment',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '\$${widget.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildSecurityInfo(bool isDark) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 16,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 8),
            Text(
              'Your payment is safe and secure.',
              style: TextStyle(
                color:
                    isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Payment Icons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildVisaIcon(),
            const SizedBox(width: 16),
            _buildMastercardIcon(),
          ],
        ),
      ],
    );
  }

  Widget _buildVisaIcon() {
    return CustomPaint(size: const Size(48, 32), painter: _VisaIconPainter());
  }

  Widget _buildMastercardIcon() {
    return CustomPaint(
      size: const Size(48, 32),
      painter: _MastercardIconPainter(),
    );
  }

  Widget _buildFooter(bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? backgroundDark : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          children: [
            Text(
              '© 2024 MediLink. All rights reserved.',
              style: TextStyle(
                color:
                    isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 24,
              children: [
                _buildFooterLink('Terms of Service'),
                _buildFooterLink('Privacy Policy'),
                _buildFooterLink('Help Center'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterLink(String text) {
    return GestureDetector(
      onTap: () {},
      child: Text(text, style: TextStyle(color: primaryColor, fontSize: 14)),
    );
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expirationController.dispose();
    _cvcController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}

// Custom painter for the MediLink icon
class _MediLinkIconPainter extends CustomPainter {
  final Color color;

  _MediLinkIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    // Draw a diamond shape (simplified version of the HTML icon)
    final path = Path();
    path.moveTo(size.width * 0.5, 0);
    path.lineTo(size.width, size.height * 0.5);
    path.lineTo(size.width * 0.5, size.height);
    path.lineTo(0, size.height * 0.5);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for Visa icon
class _VisaIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    // Draw Visa background
    paint.color = const Color(0xFF142688);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(4),
      ),
      paint,
    );

    // This is a simplified version - in a real app you'd want to use actual SVG or PNG assets
    // for better quality payment icons
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for Mastercard icon
class _MastercardIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    // Draw Mastercard background
    paint.color = const Color(0xFFEB001B);
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.5),
      size.height * 0.3,
      paint,
    );

    paint.color = const Color(0xFFF79E1B);
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.5),
      size.height * 0.3,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
