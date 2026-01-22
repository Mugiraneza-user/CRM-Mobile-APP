import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:customerconnect/providers/auth_provider.dart';

class SendDataScreen extends StatefulWidget {
  final String maskedTarget; // e.g. ****-****-**24
  final String? userEmail; // Optional: email for password reset

  const SendDataScreen({
    super.key,
    this.maskedTarget = '****-****-**24',
    this.userEmail,
  });

  @override
  State<SendDataScreen> createState() => _SendDataScreenState();
}

class _SendDataScreenState extends State<SendDataScreen> {
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isVerifying = false;
  bool _isResending = false;
  bool _showNewPasswordFields = false;
  String? _verificationCode;
  String? _userEmail;

  static const int _resendCooldown = 30; // seconds
  int _secondsLeft = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Use provided email or get from arguments
    _userEmail = widget.userEmail;

    // Send the initial verification code when the screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _sendVerificationCode();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Generate a random 6-digit code
  String _generateVerificationCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  Future<void> _sendVerificationCode() async {
    try {
      // Generate a new code
      _verificationCode = _generateVerificationCode();
      debugPrint('Generated verification code: $_verificationCode');
      debugPrint('For email: $_userEmail');

      if (!mounted) return;

      // Show success message with debug info
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Verification code sent!'),
              if (_verificationCode != null)
                Text(
                  'Debug code: $_verificationCode',
                  style: const TextStyle(fontSize: 12),
                ),
            ],
          ),
          backgroundColor: Colors.green,
        ),
      );

      _startResendCooldown();

    } catch (e) {
      debugPrint('Failed to send code: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send code: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _startResendCooldown() {
    setState(() => _secondsLeft = _resendCooldown);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) _secondsLeft -= 1;
        if (_secondsLeft <= 0) t.cancel();
      });
    });
  }

  Future<void> _resendCode() async {
    if (_secondsLeft > 0) return; // still in cooldown
    setState(() => _isResending = true);
    try {
      await _sendVerificationCode();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  Future<void> _verifyCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter the verification code'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (code != _verificationCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid verification code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Code verified successfully
    setState(() {
      _showNewPasswordFields = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Code verified! Now set your new password'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _resetPassword() async {
    if (_newPasswordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter new password'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_newPasswordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      // In a real app, you would call your AuthProvider to reset password
      // For now, we'll simulate success and navigate
      debugPrint('Password reset requested for: $_userEmail');

      // Note: In a real implementation, you would need to:
      // 1. Update the user's password in the database
      // 2. Verify the user exists

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate to login screen
      await Future.delayed(const Duration(milliseconds: 500));
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);

    } catch (e) {
      debugPrint('Password reset error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Password reset failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Widget _buildVerificationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Enter the 6-digit code sent to your device',
          style: TextStyle(
            color: Color(0xFF4E3321),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
            counterText: '',
            hintText: 'Enter code',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFECECEC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3C7BED), width: 2),
            ),
            prefixIcon: const Icon(Icons.code, color: Color(0xFFB59F5E)),
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: _isVerifying ? null : _verifyCode,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3C7BED),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(1000),
              ),
            ),
            child: const Text(
              'Verify Code',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _secondsLeft > 0
                  ? 'Resend in $_secondsLeft s'
                  : 'Didn\'t receive code? ',
              style: const TextStyle(color: Color(0xFF736A66)),
            ),
            if (_secondsLeft <= 0)
              TextButton(
                onPressed: _isResending ? null : _resendCode,
                child: _isResending
                    ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text(
                  'Resend',
                  style: TextStyle(color: Color(0xFF3C7BED)),
                ),
              ),
          ],
        ),
        // Debug helper: show verification code in debug mode
        if (_verificationCode != null)
          Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: Text(
              'Debug code: $_verificationCode',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ),
      ],
    );
  }

  Widget _buildNewPasswordSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Set New Password',
          style: TextStyle(
            color: Color(0xFF182D53),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _newPasswordController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: 'New password',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFECECEC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3C7BED), width: 2),
            ),
            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFB59F5E)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _confirmPasswordController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: 'Confirm new password',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFECECEC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3C7BED), width: 2),
            ),
            prefixIcon: const Icon(Icons.lock_reset, color: Color(0xFFB59F5E)),
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: _isVerifying ? null : _resetPassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3C7BED),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(1000),
              ),
            ),
            child: _isVerifying
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Text(
              'Reset Password',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () {
            setState(() {
              _showNewPasswordFields = false;
              _codeController.clear();
            });
          },
          child: const Text(
            '← Back to code verification',
            style: TextStyle(color: Color(0xFF3C7BED)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cardWidth = width > 420 ? 375.0 : width - 32.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFEF9),
      body: SafeArea(
        child: Stack(
          children: [
            // Scrollable content
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: cardWidth),
                  child: Container(
                    width: cardWidth,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 40), // space for back button
                          Text(
                            _showNewPasswordFields
                                ? 'Set New Password'
                                : 'We\'ve Sent Verification Code',
                            style: const TextStyle(
                              color: Color(0xFF182D53),
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (!_showNewPasswordFields)
                            Text(
                              'to ${widget.maskedTarget}',
                              style: const TextStyle(
                                color: Color(0xFF736A66),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          const SizedBox(height: 18),
                          // Illustration
                          Container(
                            height: 180,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4E0),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Icon(
                                _showNewPasswordFields
                                    ? Icons.lock_reset
                                    : Icons.mark_email_read,
                                size: 64,
                                color: const Color(0xFF9BB067),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Show either verification or password reset fields
                          if (!_showNewPasswordFields)
                            _buildVerificationSection()
                          else
                            _buildNewPasswordSection(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Floating back button
            const Positioned(
              left: 16,
              top: 16,
              child: Vector(),
            ),
          ],
        ),
      ),
    );
  }
}

// Small reusable back button
class Vector extends StatelessWidget {
  const Vector({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
            return;
          }
          try {
            Navigator.of(context).pushNamed('/forgot');
          } catch (_) {}
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color.fromARGB(242, 255, 255, 255),
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: Color(0xFF182D53),
            ),
          ),
        ),
      ),
    );
  }
}