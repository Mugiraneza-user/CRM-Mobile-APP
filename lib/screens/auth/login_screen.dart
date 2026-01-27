import 'package:customerconnect/screens/auth/termsandcondition.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:customerconnect/providers/auth_provider.dart';
import 'package:customerconnect/screens/auth/pricing_view.dart';
import 'package:customerconnect/screens/auth/signup_screen.dart';
import 'package:customerconnect/screens/auth/forgot_password.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      debugPrint('Login form validation failed');
      // Show quick feedback so it's obvious in the UI why submit didn't proceed
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fix validation errors')),
        );
      }
      return;
    }

    final authProvider = context.read<AuthProvider>();

    try {
      debugPrint('Login attempt for ${_emailController.text.trim()}');

      await authProvider.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      debugPrint('Login completed successfully');

      if (!mounted) return;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login successful — redirecting...'),
          backgroundColor: Colors.green,
        ),
      );

      // Small delay to give the SnackBar time to display
      await Future.delayed(const Duration(milliseconds: 250));

      // After successful login, go directly to the Pricing screen as part of the app flow
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const TermsAndConditionsView()),
            (route) => false,
      );

      debugPrint('Navigator pushAndRemoveUntil to PricingView executed');

    } catch (e) {
      debugPrint('Login error: $e');

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Helper method to toggle password visibility
  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  // Debug-only: Create demo account
  Future<void> _createDemoAccount() async {
    final authProvider = context.read<AuthProvider>();

    try {
      await authProvider.register(
        name: 'Demo User',
        email: 'demo@demo.com',
        password: 'password123',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo account created successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Auto-login with demo account
      await _loginWithDemo();

    } catch (e) {
      if (e.toString().contains('already registered')) {
        // If demo account already exists, just log in
        await _loginWithDemo();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Demo setup failed: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _loginWithDemo() async {
    final authProvider = context.read<AuthProvider>();

    try {
      await authProvider.login(
        email: 'demo@demo.com',
        password: 'password123',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged in with demo account — redirecting...'),
          backgroundColor: Colors.green,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 250));

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PricingView()),
            (route) => false,
      );

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Demo login failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final width = MediaQuery.of(context).size.width;
    final cardWidth = width > 420 ? 375.0 : width - 32.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFEF9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 12),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top image / illustration area
                    SizedBox(
                      height: 280,
                      child: ClipRRect(
                        borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(30)),
                        child: Image.asset(
                          'assets/images/twitter-analysis.gif',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: const Color(0xFFEFEFEF),
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                size: 48,
                                color: Colors.black26,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Form area
                    Padding(
                      padding: const EdgeInsets.fromLTRB(30, 24, 30, 20),
                      child: Column(
                        children: [
                          Text(
                            'Sign In To customerConnect',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF182D53),
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 20),

                          Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Email field
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Email Address',
                                      style: TextStyle(
                                        color: Color(0xFF182D53),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      enabled: !authProvider.isLoading,
                                      decoration: InputDecoration(
                                        hintText: 'example@gmail.com',
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 14,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(40),
                                          borderSide:
                                          const BorderSide(color: Color(0xFFB59F5E)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(40),
                                          borderSide:
                                          const BorderSide(color: Color(0xFFB59F5E)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(40),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF2C4169),
                                            width: 2,
                                          ),
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.email_outlined,
                                          color: Color(0xFFB59F5E),
                                        ),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return 'Enter your email';
                                        }
                                        if (!v.contains('@')) {
                                          return 'Enter a valid email';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                // Password field
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Password',
                                      style: TextStyle(
                                        color: Color(0xFF182D53),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: _passwordController,
                                      obscureText: _obscurePassword,
                                      enabled: !authProvider.isLoading,
                                      decoration: InputDecoration(
                                        hintText: 'Enter your password...',
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 14,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(40),
                                          borderSide:
                                          const BorderSide(color: Color(0xFFB59F5E)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(40),
                                          borderSide:
                                          const BorderSide(color: Color(0xFFB59F5E)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(40),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF2C4169),
                                            width: 2,
                                          ),
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.lock_outline,
                                          color: Color(0xFFB59F5E),
                                        ),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off
                                                : Icons.visibility,
                                            color: const Color(0xFFB59F5E),
                                          ),
                                          onPressed: _togglePasswordVisibility,
                                        ),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return 'Enter your password';
                                        }
                                        if (v.length < 6) {
                                          return 'Password must be at least 6 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 9),

                                // Sign In button matching Figma style
                                SizedBox(
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed:
                                    authProvider.isLoading ? null : _submit,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2C426A),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(936),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 22.46,
                                        vertical: 14.97,
                                      ),
                                      elevation: 0,
                                    ),
                                    child: authProvider.isLoading
                                        ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                        : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: const [
                                        Text(
                                          'Sign In',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Icon(
                                          Icons.arrow_forward,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // Links row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    TextButton(
                                      onPressed: authProvider.isLoading
                                          ? null
                                          : () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                          const SignupScreen(),
                                        ),
                                      ),
                                      child: const Text(
                                        'Don\'t have an account? Sign Up',
                                        style: TextStyle(color: Color(0xFF3C7BED)),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: authProvider.isLoading
                                      ? null
                                      : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                      const ForgotPasswordScreen(),
                                    ),
                                  ),
                                  child: const Text(
                                    'Forgot Password',
                                    style: TextStyle(color: Color(0xFF3C7BED)),
                                  ),
                                ),

                                // Debug-only helper to quickly create a demo account
                                if (kDebugMode)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    // child: TextButton(
                                    //   onPressed: authProvider.isLoading
                                    //       ? null
                                    //       : _createDemoAccount,
                                    //   child: const Text(
                                    //     'Use demo account (debug)',
                                    //     style: TextStyle(color: Colors.black54),
                                    //   ),
                                    // ),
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
            ),
          ),
        ),
      ),
    );
  }
}