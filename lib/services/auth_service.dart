// lib/services/auth_service.dart
import '/providers/auth_provider.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static AuthService get instance => _instance;

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    // This will be called from your signup screen
    // You'll need to get the provider from context
    throw UnimplementedError('Use AuthProvider instead');
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError('Use AuthProvider instead');
  }

  Future<void> logout() async {
    throw UnimplementedError('Use AuthProvider instead');
  }
}