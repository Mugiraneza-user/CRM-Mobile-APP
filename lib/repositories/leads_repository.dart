// // lib/repositories/customer_repository.dart
// import 'package:sqflite/sqflite.dart';
// import '../models/lead.dart';
// import '../database/database_helper.dart';
//
// class CustomerRepository {
//   final DatabaseHelper _dbHelper = DatabaseHelper();
//
//   // Add new customer
//   Future<int> insertCustomer(Leads customer) async {
//     final db = await _dbHelper.database;
//     return await db.insert('customers', customer.toMap());
//   }
//
//   // Get all customers
//   Future<List<Lead>> getAllCustomers() async {
//     final db = await _dbHelper.database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'customers',
//       orderBy: 'name ASC',
//     );
//     return List.generate(maps.length, (i) => Lead.fromMap(maps[i]));
//   }
//
//   // Get customer by ID
//   Future<Lead?> getCustomerById(int id) async {
//     final db = await _dbHelper.database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'customers',
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//     if (maps.isNotEmpty) {
//       return Lead.fromMap(maps.first);
//     }
//     return null;
//   }
//
//   // Update customer
//   Future<int> updateCustomer(Lead customer) async {
//     final db = await _dbHelper.database;
//     return await db.update(
//       'customers',
//       customer.toMap(),
//       where: 'id = ?',
//       whereArgs: [customer.id],
//     );
//   }
//
//   // Delete customer
//   Future<int> deleteCustomer(int id) async {
//     final db = await _dbHelper.database;
//     return await db.delete(
//       'customers',
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//   }
//
//   // Search customers
//   Future<List<Lead>> searchCustomers(String query) async {
//     final db = await _dbHelper.database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'customers',
//       where: 'name LIKE ? OR email LIKE ? OR phone LIKE ?',
//       whereArgs: ['%$query%', '%$query%', '%$query%'],
//       orderBy: 'name ASC',
//     );
//     return List.generate(maps.length, (i) => Lead.fromMap(maps[i]));
//   }
//
//   // Get customers by status
//   Future<List<Lead>> getCustomersByStatus(String status) async {
//     final db = await _dbHelper.database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'customers',
//       where: 'status = ?',
//       whereArgs: [status],
//       orderBy: 'name ASC',
//     );
//     return List.generate(maps.length, (i) => Lead.fromMap(maps[i]));
//   }
// }