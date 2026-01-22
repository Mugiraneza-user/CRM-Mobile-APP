import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 375,
        height: 812,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: Container(
            color: Colors.white,
            child: Stack(
              children: [

                Align(
                  alignment: Alignment.topCenter,
                  // centers horizontally at the top
                  child: Container(
                    width: 120,
                    height: 120,
                    margin: const EdgeInsets.only(top: 20), // space from top
                    decoration: BoxDecoration(
                       // logo background color
                      shape: BoxShape.circle,

                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/Logo1.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Center(
                          child: Icon(
                            Icons.person_outline,
                            size: 64,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // main content group (titles, illustration, button, link)
                Positioned(
                  left: 16,
                  top: 120,
                  child: SizedBox(
                    width: 343,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 0),
                        Container(
                          width: 343,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            spacing: 16,
                            children: [
                              SizedBox(
                                width: 343,
                                child: Text(
                                  'Welcome to the Customerconnect',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF182D53),
                                    fontSize: 30,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w800,
                                    height: 1.27,
                                    letterSpacing: -0.30,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 343,
                                child: Text(
                                  'Empower Your Business Relationships',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF736A66),
                                    fontSize: 18,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w500,
                                    height: 1.60,
                                    letterSpacing: -0.07,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // illustration area (person image)
                        Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2F2),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 4))],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset(
                              'assets/images/Welcome 1.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.person_outline, size: 96, color: Colors.black26)),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Get Started button (181x56)
                        SizedBox(
                          width: 181,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pushNamed('/signup'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2C426A),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1000)),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: const [
                              Text('Get Started', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                              SizedBox(width: 12),
                              Icon(Icons.arrow_forward, color: Colors.white),
                            ]),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Already have an account? Sign In
                        GestureDetector(
                          onTap: () => Navigator.of(context).pushNamed('/login'),
                          child: const Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: 'Already have an account? ', style: TextStyle(color: Color(0xFF736A66), fontSize: 14, fontWeight: FontWeight.w700)),
                                TextSpan(text: 'Sign In.', style: TextStyle(color: Color(0xFF3C7BED), fontSize: 14, fontWeight: FontWeight.w700)),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      );
  }
}

// Route wrapper ensuring status bar visibility
class WelcomeScreenPage extends StatelessWidget {
  const WelcomeScreenPage({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(child: const WelcomeScreen()),
        ),
      );
}
