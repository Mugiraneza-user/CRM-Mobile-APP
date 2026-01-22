import 'package:flutter/material.dart';
import '../admin/dashboard_screen.dart';

class TermsAndConditionsView extends StatefulWidget {
  const TermsAndConditionsView({super.key});

  @override
  State<TermsAndConditionsView> createState() => _TermsAndConditionsViewState();
}

class _TermsAndConditionsViewState extends State<TermsAndConditionsView> {
  bool _acceptedTerms = false;
  bool _acceptedPrivacy = false;
  bool _acceptedDataUsage = false;
  final ScrollController _scrollController = ScrollController();

  bool get _allAccepted => _acceptedTerms && _acceptedPrivacy && _acceptedDataUsage;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cardWidth = width > 420 ? 375.0 : width - 32.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFEFEFE),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Container(

              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      // Main header
                      const Text(
                        'Terms & Agreements',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1589EE),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Subtitle
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Opacity(
                          opacity: 0.5,
                          child: const Text(
                            'Please review and agree to our terms to continue using CustomerConnect',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Agreement Icon
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1589EE).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified_outlined,
                          size: 60,
                          color: Color(0xFF1589EE),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Terms Container
                      Container(
                        width: cardWidth - 32,
                        height: 250,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F8F8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: Scrollbar(
                          controller: _scrollController,
                          child: ListView(
                            controller: _scrollController,
                            children:  [
                              Text(
                                'CustomerConnect Terms & Conditions\n\n',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                'Last Updated: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}\n\n',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '1. Acceptance of Terms\n'
                                    'By accessing and using CustomerConnect, you agree to be bound by these terms and all applicable laws.\n\n'
                                    '2. Service Description\n'
                                    'CustomerConnect provides CRM tools for customer management, sales tracking, and business analytics.\n\n'
                                    '3. User Responsibilities\n'
                                    '• You must provide accurate information\n'
                                    '• Maintain the confidentiality of your account\n'
                                    '• Use the service for lawful purposes only\n\n'
                                    '4. Data Usage\n'
                                    'We collect and process data as described in our Privacy Policy to provide and improve our services.\n\n'
                                    '5. Subscription Terms\n'
                                    '• Free trial period: 7 days\n'
                                    '• Auto-renewal for premium features\n'
                                    '• Cancel anytime\n\n'
                                    'We may modify these terms with notice via email or in-app notification.',
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Checkboxes
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            // Terms & Conditions
                            _buildCheckboxItem(
                              title: 'Terms & Conditions',
                              subtitle: 'I have read and agree to the Terms & Conditions',
                              value: _acceptedTerms,
                              onChanged: (value) {
                                setState(() {
                                  _acceptedTerms = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(height: 12),

                            // Privacy Policy
                            _buildCheckboxItem(
                              title: 'Privacy Policy',
                              subtitle: 'I agree to the collection and use of my information as described in the Privacy Policy',
                              value: _acceptedPrivacy,
                              onChanged: (value) {
                                setState(() {
                                  _acceptedPrivacy = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(height: 12),

                            // Data Usage
                            _buildCheckboxItem(
                              title: 'Data Usage',
                              subtitle: 'I consent to the use of my data for service improvement and personalized features',
                              value: _acceptedDataUsage,
                              onChanged: (value) {
                                setState(() {
                                  _acceptedDataUsage = value ?? false;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // CTA Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ElevatedButton(
                          onPressed: _allAccepted
                              ? () {
                            // Navigate to dashboard after accepting terms
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (_) => const DashboardScreen()),
                                  (route) => false,
                            );
                          }
                              : null,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            backgroundColor: _allAccepted ? const Color(0xFF2C426A) : Colors.grey.shade400,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(1000),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _allAccepted ? Icons.verified : Icons.lock_outline,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _allAccepted ? 'Continue to Dashboard' : 'Accept All Terms',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Quick Actions
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                // Open full terms in webview or browser
                                // You can implement this based on your needs
                              },
                              icon: const Icon(
                                Icons.document_scanner_outlined,
                                size: 18,
                                color: Color(0xFF2C426A),
                              ),
                              label: const Text(
                                'Full Terms',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF2C426A),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _acceptedTerms = true;
                                  _acceptedPrivacy = true;
                                  _acceptedDataUsage = true;
                                });
                              },
                              icon: const Icon(
                                Icons.check_circle_outline,
                                size: 18,
                                color: Color(0xFF2C426A),
                              ),
                              label: const Text(
                                'Accept All',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF2C426A),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Legal Footer
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Text(
                              'By clicking "Continue to Dashboard", you acknowledge that you have read, '
                                  'understood, and agree to be bound by all of the above terms and conditions.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Divider(
                              color: Colors.grey.shade300,
                              height: 1,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),

                  // Back / return button (top-left)

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxItem({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: value ? const Color(0xFF1589EE).withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? const Color(0xFF1589EE) : Colors.grey.shade300,
          width: value ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? const Color(0xFF1589EE) : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: value ? const Color(0xFF1589EE) : Colors.grey.shade400,
                width: 2,
              ),
            ),
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.transparent,
              checkColor: Colors.white,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: value ? const Color(0xFF1589EE) : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Custom back button
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: 'Back',
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF2C426A),
              border: Border.all(color: const Color(0xFFE8EEF6), width: 1.0),
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 4))],
            ),
            child: const Center(
              child: Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}