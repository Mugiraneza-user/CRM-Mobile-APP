import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int? _selectedMethodIndex;
  bool _isSending = false;

  Color _withOpacity(Color c, double o) => c.withAlpha((o * 255).round());

  void _selectMethod(int index) {
    setState(() => _selectedMethodIndex = index);
  }

  Future<void> _sendPassword() async {
    if (_selectedMethodIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a method')),
      );
      return;
    }

    setState(() => _isSending = true);
    await Future.delayed(const Duration(seconds: 1));

    setState(() => _isSending = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset instructions sent')));
    // navigate to verification screen and pass masked target
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    Navigator.of(context).pushNamed('/verify', arguments: '****-****-**24');
  }

  // ---------------------- CARD BUILDER ----------------------

  Widget _buildMethodCard({
    required int index,
    required String title,
    required String subtitle,
    required Color accent,
  }) {
    final selected = _selectedMethodIndex == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _selectMethod(index),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? _withOpacity(accent, 0.12) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? accent : const Color(0xFFECECEC),
            ),
            boxShadow: selected
                ? [
              BoxShadow(
                color: _withOpacity(accent, 0.08),
                blurRadius: 8,
                offset: const Offset(0, 6),
              )
            ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: _withOpacity(accent, 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.person,
                  size: 36,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),

              // ---------------------- TEXT ----------------------
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4E3321),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF736A66),
                      ),
                    ),
                  ],
                ),
              ),

              // ---------------------- CIRCLE & CHECK ----------------------
              selected
                  ? Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 18,
                ),
              )
                  : Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 2,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------- MAIN BUILD ----------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFEF9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 102),

              // ---------------------- TITLES ----------------------

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Forgot Password',
                      style: TextStyle(
                        color: Color(0xFF182D53),
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Select contact details where you want to reset your password.',
                      style: TextStyle(
                        color: Color(0xFF736A66),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ---------------------- OPTIONS ----------------------

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildMethodCard(
                      index: 0,
                      title: 'Use 2FA',
                      subtitle: 'Send an OTP to your registered 2FA device',
                      accent: const Color(0xFF3C7BED),
                    ),
                    const SizedBox(height: 12),

                    _buildMethodCard(
                      index: 1,
                      title: 'Password',
                      subtitle: 'Reset via your account email',
                      accent: const Color(0xFF9BB067),
                    ),
                    const SizedBox(height: 12),

                    _buildMethodCard(
                      index: 2,
                      title: 'Google Authenticator',
                      subtitle: 'Use your authenticator app',
                      accent: const Color(0xFF4E3321),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ---------------------- BUTTON ----------------------

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isSending ? null : _sendPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C426A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(1000),
                      ),
                    ),
                    child: _isSending
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : const Text(
                      'Send Password',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
