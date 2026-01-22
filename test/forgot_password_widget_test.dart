import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:customerconnect/screens/auth/login_screen.dart';
import 'package:customerconnect/screens/auth/forgot_password.dart';

void main() {
  testWidgets('Forgot password flow navigates and sends reset then returns', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      routes: {
        '/forgot': (_) => const ForgotPasswordScreen(),
        '/login': (_) => const LoginScreen(),
      },
      home: const LoginScreen(),
    ));

    // Ensure login screen is visible
    expect(find.text('Sign In To customerConnect'), findsOneWidget);

    // Tap the 'Forgot Password' link
    final forgotFinder = find.text('Forgot Password');
    expect(forgotFinder, findsOneWidget);
    await tester.tap(forgotFinder);
    await tester.pumpAndSettle();

    // Confirm we are on the forgot password screen by looking for the subtitle
    expect(find.text('Select contact details where you want to reset your password.'), findsOneWidget);

    // Select the 'Use 2FA' option
    await tester.tap(find.text('Use 2FA'));
    await tester.pump();

    // Tap send password
    await tester.tap(find.text('Send Password'));
    // start the async flow: screen waits 1s then shows snackbar then waits 500ms and pops
    await tester.pump(const Duration(milliseconds: 1000)); // simulated network
    // snackbar is shown, wait a bit for it to appear and for pop delay
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // Expect snackbar success message visible at some point
    expect(find.text('Password reset instructions sent'), findsOneWidget);

    // After pop, login screen should be visible again
    expect(find.text('Sign In To customerConnect'), findsOneWidget);
  });
}

