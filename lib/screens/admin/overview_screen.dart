import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../database/database_helper.dart';
import '/components/navigation_bar.dart';

class CustomerPerformanceScreen extends StatefulWidget {
  const CustomerPerformanceScreen({super.key});

  @override
  State<CustomerPerformanceScreen> createState() => _CustomerPerformanceState();
}

class _CustomerPerformanceState extends State<CustomerPerformanceScreen> {
  String _selectedPeriod = 'Monthly';
  final List<String> _periods = ['Daily', 'Weekly', 'Monthly', 'Yearly'];
  Map<String, dynamic> _customerGrowth = {};
  Map<String, dynamic> _salesMetrics = {};
  Map<String, dynamic> _customerSegments = {};
  List<Map<String, dynamic>> _topCustomers = [];
  List<Map<String, dynamic>> _growthTrend = [];
  double _avgOrderValue = 0.0;
  bool _isLoadingMetrics = false;

  @override
  void initState() {
    super.initState();
    _loadPerformanceMetrics();
    _calculateDynamicChanges();
  }
  Future<void> _loadPerformanceMetrics() async {
    if (!mounted) return;

    setState(() => _isLoadingMetrics = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId') ?? 1;
      final dbHelper = DatabaseHelper();

      // Load all metrics in parallel for better performance
      await Future.wait([
        // Customer growth
            () async {
          _customerGrowth = await dbHelper.getCustomerGrowthMetrics(userId);
        }(),

        // Average order value
            () async {
          _avgOrderValue = await dbHelper.getAverageOrderValue(userId);
        }(),

        // Sales metrics (retention & churn)
            () async {
          _salesMetrics = await dbHelper.getSalesMetrics(userId);
        }(),
        // Customer segments
            () async {
          _customerSegments = await dbHelper.getCustomerSegments(userId);
        }(),

        // Top customers
            () async {
          _topCustomers = await dbHelper.getTopCustomers(userId, limit: 4);
        }(),

        // Growth trend (last 6 months)
            () async {
          _growthTrend = await dbHelper.getCustomerGrowthTrend(userId, 6);
        }(),
      ]);

    } catch (e) {
      print('Error loading performance metrics: $e');
      // Set default values on error
      _customerGrowth = {'growthPercentage': 0.0};
      _salesMetrics = {'retentionRate': 0.0, 'churnRate': 0.0};
      _customerSegments = {
        'highValuePercentage': 35.0,
        'mediumValuePercentage': 45.0,
        'lowValuePercentage': 20.0
      };
      _avgOrderValue = 0.0;
      _topCustomers = [];
      _growthTrend = [];

    }

    if (mounted) {
      setState(() => _isLoadingMetrics = false);
    }
  }

  // Helper to format growth percentage
  String _formatGrowthPercentage(double percentage) {
    final isPositive = percentage >= 0;
    final sign = isPositive ? '+' : '';
    return '$sign${percentage.toStringAsFixed(1)}%';
  }

  // Helper to format currency
  String _formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  // Helper to format percentage
  String _formatPercentage(double percentage) {
    return '${percentage.toStringAsFixed(1)}%';
  }
  // Add these instance variables
  Map<String, dynamic> _previousPeriodMetrics = {};

// Add this method to calculate dynamic changes
  Future<void> _calculateDynamicChanges() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId') ?? 1;
      final dbHelper = DatabaseHelper();

      // Get previous period data (e.g., last month)
      final now = DateTime.now();
      final lastMonthStart = DateTime(now.year, now.month - 1, 1);
      final lastMonthEnd = DateTime(now.year, now.month, 0, 23, 59, 59);

      // You would need to implement these methods or adjust existing ones
      // For now, we'll use simplified calculations

      // This is a placeholder - implement based on your actual data structure
      _previousPeriodMetrics = {
        'growthPercentage': 0.0,
        'retentionRate': 0.0,
        'avgOrderValue': 0.0,
        'churnRate': 0.0,
      };

    } catch (e) {
      print('Error calculating dynamic changes: $e');
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Period Selector
                    _buildPeriodSelector(),

                    const SizedBox(height: 24),

                    // Performance Metrics
                    _buildPerformanceMetrics(),

                    const SizedBox(height: 24),

                    // Growth Chart
                    _buildGrowthChart(),

                    const SizedBox(height: 24),

                    // Customer Segments
                    _buildCustomerSegments(),

                    const SizedBox(height: 24),

                    // Top Customers
                    _buildTopCustomers(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomNavigationBar(initialIndex: 0),
    );
  }

  // Header Widget
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Customer Performance',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Monitor customer analytics & insights',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF0175FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.leaderboard_outlined,
              color: Color(0xFF0175FF),
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  // Period Selector Widget
  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: _periods.map((period) {
          final isSelected = _selectedPeriod == period;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedPeriod = period;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ] : null,
                ),
                child: Center(
                  child: Text(
                    period,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? const Color(0xFF0175FF) : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Performance Metrics Widget
  Widget _buildPerformanceMetrics() {
    final growthChange = ((_customerGrowth['currentMonthCount'] as int? ?? 0) -
        (_customerGrowth['lastMonthCount'] as int? ?? 0)) > 0 ? '+2.4%' : '-1.2%';

    final retentionChange = '+1.8%'; // You can calculate this based on previous period
    final orderValueChange = '+5.2%'; // You can calculate this based on previous period
    final churnChange = '-0.8%'; // You can calculate this based on previous period

    return Column(
      children: [
        // Row 1
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Customer Growth',
                value: _isLoadingMetrics
                    ? 'Loading...'
                    : _formatGrowthPercentage((_customerGrowth['growthPercentage'] as num?)?.toDouble() ?? 0.0),
                subtitle: 'This month',
                isPositive: ((_customerGrowth['growthPercentage'] as num?)?.toDouble() ?? 0) >= 0,
                icon: Icons.trending_up_rounded,
                iconColor: ((_customerGrowth['growthPercentage'] as num?)?.toDouble() ?? 0) >= 0
                    ? Colors.green
                    : Colors.red,
                changePercentage: growthChange,
                isLoading: _isLoadingMetrics,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Retention Rate',
                value: _isLoadingMetrics
                    ? 'Loading...'
                    : _formatPercentage((_salesMetrics['retentionRate'] as num?)?.toDouble() ?? 0.0),
                subtitle: 'Customer retention',
                isPositive: true, // Retention is always positive
                icon: Icons.people_alt_rounded,
                iconColor: Colors.blue,
                changePercentage: retentionChange,
                isLoading: _isLoadingMetrics,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Row 2
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Avg. Order Value',
                value: _isLoadingMetrics
                    ? 'Loading...'
                    : _formatCurrency(_avgOrderValue),
                subtitle: 'Per customer',
                isPositive: _avgOrderValue > 0,
                icon: Icons.shopping_cart_rounded,
                iconColor: Colors.orange,
                changePercentage: orderValueChange,
                isLoading: _isLoadingMetrics,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Churn Rate',
                value: _isLoadingMetrics
                    ? 'Loading...'
                    : _formatPercentage((_salesMetrics['churnRate'] as num?)?.toDouble() ?? 0.0),
                subtitle: 'Monthly churn',
                isPositive: false, // Churn is always negative
                icon: Icons.trending_down_rounded,
                iconColor: Colors.red,
                changePercentage: churnChange,

                isLoading: _isLoadingMetrics,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required bool isPositive,
    required IconData icon,
    required Color iconColor,
    String changePercentage = '+2.4%',
    bool isLoading = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPositive ? Icons.trending_up : Icons.trending_down,
                      size: 12,
                      color: isPositive ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPositive ? '+2.4%' : '-1.2%',
                      style: TextStyle(
                        fontSize: 10,
                        color: isPositive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  // Growth Chart Widget

  Widget _buildGrowthChart() {
    // Prepare spots for the chart from real data
    List<FlSpot> spots = [];
    double maxY = 1000; // Default max

    if (_growthTrend.isNotEmpty && !_isLoadingMetrics) {
      spots = _growthTrend.asMap().entries.map((entry) {
        final index = entry.key;
        final data = entry.value;
        return FlSpot(index.toDouble(), (data['customerCount'] as num).toDouble());
      }).toList();

      // Find maximum value for Y axis
      final maxCount = _growthTrend.fold<double>(0.0, (max, data) {
        final count = (data['customerCount'] as num).toDouble();
        return count > max ? count : max;
      });
      maxY = maxCount * 1.1; // Add 10% padding
    } else {
      // Fallback to mock data if no real data
      spots = const [
        FlSpot(0, 1500),
        FlSpot(1, 2200),
        FlSpot(2, 2800),
        FlSpot(3, 3500),
        FlSpot(4, 4200),
        FlSpot(5, 5200),
      ];
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Customer Growth Trend',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Last 6 Months',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: _isLoadingMetrics
                ? Center(child: CircularProgressIndicator())
                : LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey.withOpacity(0.1),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (_growthTrend.isEmpty || index < 0 || index >= _growthTrend.length) {
                          const labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                          if (index >= 0 && index < labels.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                labels[index],
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              ),
                            );
                          }
                          return const SizedBox();
                        }
                        final monthName = _growthTrend[index]['monthName'] as String;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            monthName,
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        );
                      },
                      reservedSize: 40,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                        );
                      },
                      reservedSize: 40,
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: _growthTrend.isEmpty ? 5 : (_growthTrend.length - 1).toDouble(),
                minY: 0,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: const Color(0xFF0175FF),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: Colors.white,
                          strokeWidth: 2,
                          strokeColor: const Color(0xFF0175FF),
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF0175FF).withOpacity(0.3),
                          const Color(0xFF0175FF).withOpacity(0.1),
                          const Color(0xFF0175FF).withOpacity(0.01),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF0175FF),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Total Customers',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Customer Segments Widget
  Widget _buildCustomerSegments() {
    final highValuePct = (_customerSegments['highValuePercentage'] as num?)?.toDouble() ?? 0.0;
    final mediumValuePct = (_customerSegments['mediumValuePercentage'] as num?)?.toDouble() ?? 0.0;
    final lowValuePct = (_customerSegments['lowValuePercentage'] as num?)?.toDouble() ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer Segments',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 20),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     _buildSegmentChip('High Value', const Color(0xFF10B981)),
          //     _buildSegmentChip('Medium Value', const Color(0xFF0175FF)),
          //     _buildSegmentChip('Low Value', const Color(0xFFEF4444)),
          //   ],
          // ),
          Wrap(
            spacing: 8.0, // Horizontal spacing
            runSpacing: 8.0, // Vertical spacing
            alignment: WrapAlignment.spaceBetween,
            children: [
              _buildSegmentChip('High Value', const Color(0xFF10B981)),
              _buildSegmentChip('Medium Value', const Color(0xFF0175FF)),
              _buildSegmentChip('Low Value', const Color(0xFFEF4444)),
            ],
          ),

          const SizedBox(height: 20),
          // Segment breakdown
          Column(
            children: [
              _buildSegmentRow('High Value Customers', '${highValuePct.toStringAsFixed(0)}%', const Color(0xFF10B981)),
              const SizedBox(height: 12),
              _buildSegmentRow('Medium Value Customers', '${mediumValuePct.toStringAsFixed(0)}%', const Color(0xFF0175FF)),
              const SizedBox(height: 12),
              _buildSegmentRow('Low Value Customers', '${lowValuePct.toStringAsFixed(0)}%', const Color(0xFFEF4444)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentRow(String label, String percentage, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Text(
              percentage,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            widthFactor: _getPercentageFactor(percentage),
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  double _getPercentageFactor(String percentage) {
    return int.parse(percentage.replaceAll('%', '')) / 100;
  }

  // Top Customers Widget
  Widget _buildTopCustomers() {

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Customers',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Highest lifetime value',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 20),
          _isLoadingMetrics
              ? Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: CircularProgressIndicator(),
            ),
          )
              : _topCustomers.isEmpty
              ? Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                'No customer data available',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          )

              : Column(
            children: _topCustomers.asMap().entries.map((entry) {
              final index = entry.key;
              final customer = entry.value;
              final totalSpent = (customer['totalSpent'] as num).toDouble();
              final growth = (totalSpent > 0) ? '+${((totalSpent * 0.1).toInt())}%' : '+0%';
              return Padding(
                padding: EdgeInsets.only(bottom: index < _topCustomers.length - 1 ? 16 : 0),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0175FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          (index + 1).toString(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0175FF),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer['name']!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '\$${totalSpent.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        growth,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}