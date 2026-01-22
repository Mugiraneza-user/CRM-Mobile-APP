import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:customerconnect/screens/auth/welcome.dart';
import 'package:customerconnect/screens/auth/login_screen.dart';
import 'package:customerconnect/screens/auth/signup_screen.dart';

void main() {
  testWidgets('Welcome screen has welcome text, buttons and navigates', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreenPage(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
      },
    ));

    await tester.pumpAndSettle();

    // Verify welcome banner text
    expect(find.textContaining('Welcome to the Customerconnect'), findsOneWidget);

    // Verify buttons exist
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.textContaining('Create accounts'), findsOneWidget);

    // Tap Get Started -> should navigate to LoginScreen (we used push so use push check)
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);

    // Go back
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tap Create accounts -> navigates to SignupScreen
    await tester.tap(find.textContaining('Create accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Sign Up'), findsOneWidget);
  });
}

