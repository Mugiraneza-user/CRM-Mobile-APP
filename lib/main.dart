import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:customerconnect/screens/auth/welcome.dart';
import 'package:customerconnect/screens/auth/login_screen.dart';
import 'package:customerconnect/screens/auth/signup_screen.dart';
import 'package:customerconnect/screens/auth/forgot_password.dart';
import 'package:customerconnect/screens/auth/send_data.dart' as send_data_screen;
import 'package:customerconnect/screens/auth/pricing_view.dart';
import 'package:customerconnect/screens/shared/home_screen.dart';
import 'providers/leads_provider.dart';
import '/models/cart_model.dart';
import 'providers/auth_provider.dart';
import 'database/database_helper.dart'; // Add for SQLite initialization
import '/screens/admin/dashboard_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  await DatabaseHelper().database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => CartModel()),
      ],
      child: MaterialApp(
        title: 'Customerconnect',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const WelcomeScreenPage(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/forgot': (context) => const ForgotPasswordScreen(),
          '/home': (context) => const DashboardScreen(),
          '/verify': (context) {
            final args = ModalRoute.of(context)?.settings.arguments;
            String masked = '****-****-**24';
            if (args is String && args.isNotEmpty) masked = args;
            return send_data_screen.SendDataScreen(maskedTarget: masked);
          },
          '/pricing': (context) => const PricingView(),
        },
      ),
    );
  }
}