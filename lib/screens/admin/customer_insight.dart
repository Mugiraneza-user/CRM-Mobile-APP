import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mysql1/mysql1.dart';
import 'package:sqflite/sqflite.dart';

import 'customer.dart' as Customer;
import 'customer_insight_graph.dart';
import 'item_screen.dart';
import 'recent_order_page.dart';
import '/database/app_database.dart';

class CustomerInsightPage extends StatefulWidget {
  final String customerName;

  const CustomerInsightPage({super.key, required this.customerName});

  @override
  State<CustomerInsightPage> createState() => _CustomerInsightPageState();
}

class _CustomerInsightPageState extends State<CustomerInsightPage> {
  late Future<Customer.Customer> customerFuture;
  late Future<List<Map<String, dynamic>>> salesDataFuture;
  late Future<List<Map<String, dynamic>>> productsFuture;

  int customerId = 0;

  @override
  void initState() {
    super.initState();
    customerFuture = _fetchCustomer();
    salesDataFuture = Future.value([]);
    productsFuture = Future.value([]);
  }

  /* -------------------- CUSTOMER -------------------- */

  Future<Customer.Customer> _fetchCustomer() async {
    final db = await AppDatabase.database;

    final result = await db.query(
      'customer',
      where: 'company_name = ? AND status = ?',
      whereArgs: [widget.customerName, 1],
      limit: 1,
    );

    if (result.isEmpty) {
      throw Exception('Customer not found');
    }

    final row = result.first;
    customerId = row['id'] as int? ?? 0;

    salesDataFuture = _fetchSalesData(customerId);
    productsFuture = _fetchProducts(customerId);

    return Customer.Customer(
      id: row['id'] as int? ?? 0,
      companyName: row['company_name'] as String? ?? '',
      addressLine1: row['address_line_1'] as String? ?? '',
      addressLine2: row['address_line_2'] as String? ?? '',
      contactNumber: row['contact_number'] as String? ?? '',
      email: row['email'] as String? ?? '',
      customerRate: row['customer_rate']?.toString() ?? '',
      discountRate: row['discount_rate'] as int? ?? 0,
    );
  }

  /* -------------------- SALES DATA -------------------- */

  Future<List<Map<String, dynamic>>> _fetchSalesData(int customerId) async {
    final db = await AppDatabase.database;

    return db.rawQuery('''
      SELECT 
        strftime('%Y', created) AS sales_year,
        strftime('%m', created) AS sales_month,
        SUM(final_total) AS total_sales
      FROM cart
      WHERE customer_id = ?
        AND created >= date('now', '-12 months')
      GROUP BY sales_year, sales_month
      ORDER BY sales_year DESC, sales_month DESC
    ''', [customerId]);
  }

  /* -------------------- PRODUCTS -------------------- */

  Future<List<Map<String, dynamic>>> _fetchProducts(int customerId) async {
    final db = await AppDatabase.database;

    return db.rawQuery('''
      SELECT 
        p.product_name,
        p.photo1,
        p.photo2,
        p.photo3,
        p.description,
        p.price_by_uom,
        ci.uom
      FROM cart_item ci
      JOIN product p ON ci.product_id = p.id
      WHERE ci.customer_id = ?
        AND p.status = 1
      GROUP BY p.product_name, p.photo1, ci.uom
      LIMIT 10
    ''', [customerId]);
  }

  /* -------------------- NAVIGATION -------------------- */

  Future<void> _navigateToItemScreen(String productName) async {
    final db = await AppDatabase.database;

    final result = await db.query(
      'product',
      where: 'product_name = ? AND status = ?',
      whereArgs: [productName, 1],
      limit: 1,
    );

    if (result.isEmpty) return;

    final product = result.first;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ItemScreen(
          productId: product['id'] as int? ?? 0,
          productName: product['product_name'] as String? ?? '',
          itemAssetNames: [
            product['photo1'] as String? ?? '',
            product['photo2'] as String? ?? '',
            product['photo3'] as String? ?? '',
          ],
          itemDescription: Blob.fromBytes( // ✅ Convert String to Blob
            utf8.encode(product['description'] as String? ?? ''),
          ),
          // itemDescription: product['description'] as String? ?? '',
          priceByUom: product['price_by_uom'] as String? ?? '',
        ),
      ),
    );
  }

  /* -------------------- UI -------------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Insight'),
        backgroundColor: const Color(0xff004c87),
      ),
      body: FutureBuilder(
        future: Future.wait([customerFuture, salesDataFuture, productsFuture]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No data available'));
          }

          final customer = snapshot.data![0] as Customer.Customer;
          final products = snapshot.data![2] as List<Map<String, dynamic>>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.companyName,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                SizedBox(
                  height: 400,
                  child: CustomerSalesReport(customerId: customerId),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 250,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: products.length,
                    itemBuilder: (_, index) {
                      final p = products[index];
                      return GestureDetector(
                        onTap: () =>
                            _navigateToItemScreen(p['product_name'] as String? ?? ''),
                        child: Card(
                          child: Column(
                            children: [
                              CachedNetworkImage(
                                imageUrl: p['photo1'] as String? ?? '',
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                              Text(p['product_name'] as String? ?? ''),
                              Text(p['uom'] as String? ?? ''),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
