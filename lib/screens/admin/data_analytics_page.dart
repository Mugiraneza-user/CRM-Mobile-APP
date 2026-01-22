import 'package:flutter/material.dart';
import '/database/database_helper.dart';

class SimpleAnalyticsPage extends StatefulWidget {
  const SimpleAnalyticsPage({super.key});

  @override
  State<SimpleAnalyticsPage> createState() => _SimpleAnalyticsPageState();
}

class _SimpleAnalyticsPageState extends State<SimpleAnalyticsPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  int _userId = 1;
  bool _isLoading = true;

  // Simple data structure
  double _totalRevenue = 0;
  int _totalSales = 0;
  double _todayRevenue = 0;
  double _averageOrderValue = 0;
  List<Map<String, dynamic>> _recentSales = [];
  List<Map<String, dynamic>> _topProducts = [];

  @override
  void initState() {
    super.initState();
    _loadSimpleData();
  }

  Future<void> _loadSimpleData() async {
    try {
      // Load each data point separately for clarity
      final salesStats = await _dbHelper.getSalesStatistics(_userId);
      final recentSales = await _dbHelper.getRecentSales(_userId, limit: 5);
      final topProducts = await _getSimpleTopProducts();

      setState(() {
        _totalRevenue = (salesStats['totalRevenue'] as num?)?.toDouble() ?? 0;
        _totalSales = (salesStats['totalSales'] as int?) ?? 0;
        _todayRevenue = (salesStats['todayRevenue'] as num?)?.toDouble() ?? 0;
        _averageOrderValue = (salesStats['averageSale'] as num?)?.toDouble() ?? 0;
        _recentSales = recentSales;
        _topProducts = topProducts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<List<Map<String, dynamic>>> _getSimpleTopProducts() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        p.name,
        SUM(si.quantity) as totalSold
      FROM sale_items si
      JOIN sales s ON si.saleId = s.id
      JOIN products p ON si.productId = p.id
      WHERE s.userId = ? AND s.status = 'completed'
      GROUP BY p.id, p.name
      ORDER BY totalSold DESC
      LIMIT 5
    ''', [_userId]);

    return result.map((row) => ({
      'name': row['name'] ?? 'Unknown',
      'totalSold': row['totalSold'] ?? 0,
    })).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Business Analytics',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xff0175FF),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadSimpleData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadSimpleData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header
            const SizedBox(height: 8),
            const Text(
              'Business Overview',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Real-time data from your database',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),

            // Key Metrics Row 1
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'Total Revenue',
                    value: '₹${_totalRevenue.toStringAsFixed(2)}',
                    icon: Icons.currency_rupee,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Total Sales',
                    value: _totalSales.toString(),
                    icon: Icons.shopping_cart,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Key Metrics Row 2
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: "Today's Revenue",
                    value: '₹${_todayRevenue.toStringAsFixed(2)}',
                    icon: Icons.today,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Avg Order',
                    value: '₹${_averageOrderValue.toStringAsFixed(2)}',
                    icon: Icons.analytics,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Recent Sales Section
            _buildSectionHeader(
              title: 'Recent Sales',
              icon: Icons.receipt,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: _recentSales.isEmpty
                      ? [
                    const Text(
                      'No recent sales',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ]
                      : _recentSales.map((sale) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                sale['customerName']?.toString() ??
                                    'Customer',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                sale['saleNumber']?.toString() ??
                                    'N/A',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '₹${(sale['finalAmount'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Top Products Section
            _buildSectionHeader(
              title: 'Top Selling Products',
              icon: Icons.star,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: _topProducts.isEmpty
                      ? [
                    const Text(
                      'No product sales data',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ]
                      : _topProducts.map((product) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              product['name']?.toString() ??
                                  'Product',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${product['totalSold']?.toString() ?? '0'} sold',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Monthly Performance - Fixed version
            _buildSectionHeader(
              title: 'Monthly Performance',
              icon: Icons.timeline,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _dbHelper.getMonthlySalesData(_userId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Text(
                        'No monthly data available',
                        style: TextStyle(color: Colors.grey),
                      );
                    }

                    final monthlyData = snapshot.data!;

                    // FIXED: Correct way to find max sales
                    int maxSales = 0;
                    for (var data in monthlyData) {
                      final salesCount = (data['salesCount'] as int?) ?? 0;
                      if (salesCount > maxSales) {
                        maxSales = salesCount;
                      }
                    }

                    return Column(
                      children: [
                        SizedBox(
                          height: 150,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: monthlyData.map((data) {
                              final sales =
                                  (data['salesCount'] as int?) ?? 0;
                              // FIXED: Convert to double and calculate percentage
                              final heightPercentage = maxSales > 0
                                  ? sales / maxSales
                                  : 0.0;
                              final barHeight = heightPercentage * 120;

                              return Column(
                                mainAxisAlignment:
                                MainAxisAlignment.end,
                                children: [
                                  Text(
                                    sales.toString(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Container(
                                  //   width: 24,
                                  //   height: barHeight, // Now it's a double
                                  //   decoration: BoxDecoration(
                                  //     color: const Color(0xff0175FF),
                                  //     borderRadius:
                                  //     BorderRadius.circular(4),
                                  //   ),
                                  // ),
                                  // 🔹 BAR AREA (flexible, prevents overflow)
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        width: 24,
                                        height: barHeight,
                                        decoration: BoxDecoration(
                                          color: const Color(0xff0175FF),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data['monthName']?.toString() ?? '',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Monthly Sales Trend'),
                            Text(
                              '${DateTime.now().year}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Customer Insights
            _buildSectionHeader(
              title: 'Customer Insights',
              icon: Icons.people,
            ),
            const SizedBox(height: 12),
            FutureBuilder<Map<String, dynamic>>(
              future: _dbHelper.getCustomerSegments(_userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                final segments = snapshot.data ?? {};
                final highValue =
                    (segments['highValue'] as int?) ?? 0;
                final mediumValue =
                    (segments['mediumValue'] as int?) ?? 0;
                final lowValue =
                    (segments['lowValue'] as int?) ?? 0;
                final total = highValue + mediumValue + lowValue;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            _buildCustomerSegment(
                              'High Value',
                              highValue,
                              Colors.green,
                              total > 0 ? (highValue / total * 100) : 0,
                            ),
                            _buildCustomerSegment(
                              'Medium',
                              mediumValue,
                              Colors.blue,
                              total > 0 ? (mediumValue / total * 100) : 0,
                            ),
                            _buildCustomerSegment(
                              'Low Value',
                              lowValue,
                              Colors.orange,
                              total > 0 ? (lowValue / total * 100) : 0,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Customers'),
                            Text(
                              total.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // Empty space at bottom
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xff0175FF)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerSegment(
      String label,
      int count,
      Color color,
      double percentage,
      ) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}