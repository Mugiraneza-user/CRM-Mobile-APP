// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _repository = AuthRepository();
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  // Check if user is logged in on app start
  Future<void> checkAuthStatus() async {
    // You can implement auto-login with SharedPreferences
    // For now, we'll just clear any existing session
    _currentUser = null;
    notifyListeners();
  }

  // Register new user
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Check if email exists
      final emailExists = await _repository.emailExists(email);
      if (emailExists) {
        throw Exception('Email already registered. Please login or use a different email.');
      }

      // Create user object
      final user = User(
        name: name,
        email: email,
        password: password, // In real app, hash this!
      );

      // Save to database
      final id = await _repository.registerUser(user);
      user.id = id;

      _currentUser = user;

      // You might want to save login state to SharedPreferences
      // await _saveAuthState(user);

    } catch (e) {
      _currentUser = null;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login user
  Future<void> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _repository.login(email, password);
      if (user == null) {
        throw Exception('Invalid email or password');
      }

      _currentUser = user;

      // Save login state
      // await _saveAuthState(user);

    } catch (e) {
      _currentUser = null;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout user
  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();

    // Clear saved auth state
    // await _clearAuthState();
  }

  // Update user profile
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    if (_currentUser == null) {
      throw Exception('User not logged in');
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Check if email is being changed and if it already exists
      if (email != _currentUser!.email) {
        final emailExists = await _repository.emailExists(email);
        if (emailExists) {
          throw Exception('Email already registered');
        }
      }

      final updatedUser = _currentUser!.copyWith(
        name: name,
        email: email,
      );

      await _repository.updateUser(updatedUser);
      _currentUser = updatedUser;

    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      throw Exception('User not logged in');
    }

    // Verify current password
    if (currentPassword != _currentUser!.password) {
      throw Exception('Current password is incorrect');
    }

    await _repository.changePassword(_currentUser!.id!, newPassword);
    _currentUser = _currentUser!.copyWith(password: newPassword);
    notifyListeners();
  }

// Private method to save auth state (optional - using SharedPreferences)
// Future<void> _saveAuthState(User user) async {
//   final prefs = await SharedPreferences.getInstance();
//   await prefs.setInt('userId', user.id!);
// }

// Future<void> _clearAuthState() async {
//   final prefs = await SharedPreferences.getInstance();
//   await prefs.remove('userId');
// }

// Future<void> loadSavedAuth() async {
//   final prefs = await SharedPreferences.getInstance();
//   final userId = prefs.getInt('userId');
//   if (userId != null) {
//     final user = await _repository.getUserById(userId);
//     if (user != null) {
//       _currentUser = user;
//       notifyListeners();
//     }
//   }
// }
}