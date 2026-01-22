import 'package:flutter/material.dart';
import '../admin/dashboard_screen.dart';

class PricingView extends StatelessWidget {
  const PricingView({super.key});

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
              width: cardWidth,
              decoration: BoxDecoration(
                color: const Color(0xFFFEFEFE),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      // Main header
                      const Text(
                        'Get Premium',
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
                            'Unlock advanced features and insights with our Premium CRM Subscription',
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
                      // Banner image
                      Container(
                        width: cardWidth - 34,
                        height: 216,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          image: DecorationImage(
                            image: AssetImage('assets/images/icon-reward.gif'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Annual Price Card
                      _buildPriceCard(
                        title: 'Annual Price',
                        subtitle: 'First 30-day free - then \$999/Year',
                        highlight: 'Best Value',
                        isAnnual: true,
                      ),
                      const SizedBox(height: 16),
                      // Monthly Price Card
                      _buildPriceCard(
                        title: 'Monthly Price',
                        subtitle: 'First 30-day free - then \$99/Month',
                        highlight: '',
                        isAnnual: false,
                      ),
                      const SizedBox(height: 10),
                      // CTA Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ElevatedButton(
                          onPressed: () {
                            // After starting the free trial, navigate to admin dashboard and clear the stack
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (_) => const DashboardScreen()),
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            backgroundColor: const Color(0xFF2C426A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(1000),
                            ),
                          ),
                          child: const Text(
                            'Start 7 day free trial',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Footer
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Opacity(
                              opacity: 0.9,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    'By placing up, you agree to our ',
                                    style: TextStyle(fontSize: 15, color: Colors.black),
                                  ),
                                  Text(
                                    'Terms and Condition',
                                    style: TextStyle(fontSize: 15, color: Color(0xFF2C426A)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Opacity(
                              opacity: 0.9,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    'Learn how we use your data in our ',
                                    style: TextStyle(fontSize: 15, color: Colors.black),
                                  ),
                                  Text(
                                    'Privacy Policy',
                                    style: TextStyle(fontSize: 15, color: Color(0xFF2C426A)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Bottom drag indicator
                    ],
                  ),

                  // Back / return button (top-left)
                  const Positioned(
                    left: 16,
                    top: 16,
                    child: Vector(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceCard({
    required String title,
    required String subtitle,
    required String highlight,
    required bool isAnnual,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(color: Color(0x19B0B0B0), blurRadius: 20, offset: Offset(0, 10)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Color(0xFF383838))),
                const SizedBox(height: 6),
                Text(subtitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFF0058A5))),
              ],
            ),
          ),
          if (highlight.isNotEmpty)
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF19568C),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  highlight,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Small reusable back/return button used on artboard screens
class Vector extends StatelessWidget {
  const Vector({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // Prefer to pop the current route if possible
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
            return;
          }

          // Fallback: try to navigate to the verification screen (SendData)
          // This covers cases where the pricing screen was pushed after clearing the stack.
          try {
            Navigator.of(context).pushNamed('/verify');
            return;
          } catch (_) {}

          // Last resort: go to login so user has somewhere to go
          try {
            Navigator.of(context).pushNamed('/login');
          } catch (_) {
            // If even that fails, do nothing.
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: 'Back',
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              // Use a visible color and a subtle border so button is readable on white backgrounds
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
