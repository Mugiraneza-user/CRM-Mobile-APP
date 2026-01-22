// // lib/providers/customer_provider.dart
// import 'package:flutter/material.dart';
// import '../models/lead.dart';
// import '../repositories/leads_repository.dart';
//
// class CustomerProvider with ChangeNotifier {
//   final CustomerRepository _repository = CustomerRepository();
//   List<Lead> _customers = [];
//   bool _isLoading = false;
//
//   List<Lead> get customers => _customers;
//   bool get isLoading => _isLoading;
//
//   Future<void> loadCustomers() async {
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       _customers = await _repository.getAllCustomers();
//     } catch (error) {
//       print('Error loading customers: $error');
//       _customers = [];
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<void> addCustomer(Lead customer) async {
//     try {
//       final id = await _repository.insertCustomer(customer);
//       customer.id = id;
//       _customers.add(customer);
//       _customers.sort((a, b) => a.name.compareTo(b.name));
//       notifyListeners();
//     } catch (error) {
//       print('Error adding customer: $error');
//       rethrow;
//     }
//   }
//
//   Future<void> updateCustomer(Lead customer) async {
//     try {
//       await _repository.updateCustomer(customer);
//       final index = _customers.indexWhere((c) => c.id == customer.id);
//       if (index != -1) {
//         _customers[index] = customer;
//         notifyListeners();
//       }
//     } catch (error) {
//       print('Error updating customer: $error');
//       rethrow;
//     }
//   }
//
//   Future<void> deleteCustomer(int id) async {
//     try {
//       await _repository.deleteCustomer(id);
//       _customers.removeWhere((customer) => customer.id == id);
//       notifyListeners();
//     } catch (error) {
//       print('Error deleting customer: $error');
//       rethrow;
//     }
//   }
//
//   Future<List<Lead>> searchCustomers(String query) async {
//     return await _repository.searchCustomers(query);
//   }
// }