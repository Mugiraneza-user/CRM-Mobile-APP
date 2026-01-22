// lib/repositories/auth_repository.dart
import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import '../database/database_helper.dart';

class AuthRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Check if email already exists
  Future<bool> emailExists(String email) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return maps.isNotEmpty;
  }

  // Register new user
  Future<int> registerUser(User user) async {
    final db = await _dbHelper.database;

    // Check if email already exists
    if (await emailExists(user.email)) {
      throw Exception('Email already registered');
    }

    return await db.insert('users', user.toMap());
  }

  // Login user
  Future<User?> login(String email, String password) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ? AND password = ? AND isActive = 1',
      whereArgs: [email, password],
    );

    if (maps.isNotEmpty) {
      final user = User.fromMap(maps.first);

      // Update last login time
      await db.update(
        'users',
        {'lastLogin': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [user.id],
      );

      return user;
    }
    return null;
  }

  // Get user by ID
  Future<User?> getUserById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // Update user profile
  Future<int> updateUser(User user) async {
    final db = await _dbHelper.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // Delete user (soft delete)
  Future<int> deleteUser(int id) async {
    final db = await _dbHelper.database;
    return await db.update(
      'users',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Change password
  Future<int> changePassword(int userId, String newPassword) async {
    final db = await _dbHelper.database;
    return await db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
}