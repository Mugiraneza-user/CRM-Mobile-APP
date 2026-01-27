import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:customerconnect/screens/admin/overview_screen.dart';
import 'package:customerconnect/screens/admin/product_screen.dart';
import 'package:customerconnect/screens/admin/sales_screen.dart';
import 'package:customerconnect/providers/auth_provider.dart';
import 'package:customerconnect/components/navigation_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/database/database_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});


  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double _currentMonthRevenue = 0.0;
  bool _isLoadingRevenue = false;
  bool isNameVisible = true;
  int _currentMonthSales = 0;
  bool _isLoadingSalesData = false;

  List<Map<String, dynamic>> _monthlyData = [];
  Map<String, dynamic> _yearlyComparison = {};
  bool _isLoadingStatistics = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentMonthRevenue();
    _loadSalesData();
    _loadStatisticsData();
  }

  Future<void> _loadStatisticsData() async {
    if (!mounted) return;

    setState(() => _isLoadingStatistics = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId') ?? 1;
      final dbHelper = DatabaseHelper();

      // Load monthly data
      _monthlyData = await dbHelper.getMonthlySalesData(userId);

      // Load yearly comparison
      _yearlyComparison = await dbHelper.getYearlyComparison(userId);
    } catch (e) {
      print('Error loading statistics: $e');
      _monthlyData = [];
      _yearlyComparison = {};
    }

    if (mounted) {
      setState(() => _isLoadingStatistics = false);
    }
  }

  // Helper to calculate max revenue for scaling bars
  double get _maxRevenue {
    if (_monthlyData.isEmpty) return 1.0; // Avoid division by zero

    final maxRevenue = _monthlyData
        .map((data) => data['revenue'] as double)
        .reduce((a, b) => a > b ? a : b);

    return maxRevenue > 0 ? maxRevenue : 1.0;
  }

  // Helper to get chart title
  String get _chartTitle {
    final now = DateTime.now();
    final year = now.year;
    final comparison = _yearlyComparison;

    if (comparison.isEmpty) return 'Annual Performance';

    final currentRevenue = (comparison['currentYear']['revenue'] as num?)
        ?.toDouble() ?? 0.0;
    final revenueGrowth = (comparison['revenueGrowth'] as num?)?.toDouble() ??
        0.0;

    if (revenueGrowth > 0) {
      return '${year} Performance (+${revenueGrowth.toStringAsFixed(
          1)}% from last year)';
    } else {
      return '${year} Performance';
    }
  }

  Future<void> _loadCurrentMonthRevenue() async {
    if (!mounted) return;

    setState(() => _isLoadingRevenue = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId') ?? 1;
      final dbHelper = DatabaseHelper();

      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final stats = await dbHelper.getSalesStatistics(userId);
      _currentMonthRevenue = stats['totalRevenue'] as double;
    } catch (e) {
      print('Error loading revenue: $e');
      _currentMonthRevenue = 0.0;
    }

    if (mounted) {
      setState(() => _isLoadingRevenue = false);
    }
  }

  // NEW: Method to load sales data
  Future<void> _loadSalesData() async {
    if (!mounted) return;

    setState(() => _isLoadingSalesData = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId') ?? 1;
      final dbHelper = DatabaseHelper();

      // Get current month sales count
      _currentMonthSales = await dbHelper.getCurrentMonthSalesCount(userId);
    } catch (e) {
      print('Error loading sales data: $e');
      _currentMonthSales = 0;
    }

    if (mounted) {
      setState(() => _isLoadingSalesData = false);
    }
  }

  String _getGrowthMessage() {
    // For now, you can use a static message or calculate simple growth
    // You can enhance this later with actual growth calculation
    if (_currentMonthSales > 0) {
      return 'Your sales are performing well this month';
    } else {
      return 'No sales recorded this month yet';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;
    final displayName = (user?.name != null && user!.name.isNotEmpty)
        ? user.name
        : 'User';

    final size = MediaQuery
        .of(context)
        .size;
    final cardWidth = size.width > 420 ? 375.0 : size.width - 32.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: cardWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Section
                  _buildHeader(displayName),

                  const SizedBox(height: 20),

                  // Quick Actions
                  _buildQuickActions(context, displayName),

                  const SizedBox(height: 20),

                  // Sales Overview Card
                  _buildSalesOverviewCard(context),

                  const SizedBox(height: 20),

                  // Sales Statistics Card
                  _buildSalesStatisticsCard(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CustomNavigationBar(initialIndex: 0),
    );
  }

  // Header Widget
  Widget _buildHeader(String displayName) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0175FF), Color(0xFF2D8CFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Text(
                  //   displayName,
                  //   style: const TextStyle(
                  //     color: Colors.white,
                  //     fontSize: 20,
                  //     fontWeight: FontWeight.w700,
                  //     fontFamily: 'Poppins',
                  //   ),
                  // ),
                  /// SHOW / HIDE NAME
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: isNameVisible
                        ? Text(
                      displayName,
                      key: const ValueKey('visible'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                      ),
                    )
                        : const SizedBox(
                      key: ValueKey('hidden'),
                      height: 24,
                    ),
                  ),

                ],
              ),
              // Container(
              //   width: 44,
              //   height: 44,
              //   decoration: BoxDecoration(
              //     color: Colors.white.withOpacity(0.2),
              //     borderRadius: BorderRadius.circular(12),
              //   ),
              //   child: const Icon(
              //     Icons.notifications_outlined,
              //     color: Colors.white,
              //     size: 22,
              //   ),
              // ),
              /// EYE ICON
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    isNameVisible = !isNameVisible;
                  });
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isNameVisible
                        ? Icons.visibility       // 👁️ open
                        : Icons.visibility_off,  // 🙈 closed
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Total Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _isLoadingRevenue
                  ? const SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  color: Colors.white,
                  backgroundColor: Colors.white30,
                ),
              )
                  : Text(
                '\$${_currentMonthRevenue.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'This Month',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(
                  Icons.trending_up,
                  color: Colors.green,
                  size: 14,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '+1.7% from last month',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Quick Actions Widget
  Widget _buildQuickActions(BuildContext context, String displayName) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context: context,
                  title: 'Sales',
                  icon: Icons.people_outline,
                  color: const Color(0xFF0175FF),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SalesManagementScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  context: context,
                  title: 'Product',
                  icon: Icons.shopping_bag_outlined,
                  color: const Color(0xFF10B981),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) =>
                          ProductManagementScreen(displayName: displayName)),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.shade200,
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Sales Overview Card
  Widget _buildSalesOverviewCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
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
                'Sales Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CustomerPerformanceScreen()),
                    );
                  },
                  child: const Text(
                    'Weekly',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),



          const SizedBox(height: 12),

          // Growth Message
          _isLoadingSalesData
              ? Container(
            height: 20,
            width: 250,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
          )
              : Text(
            _getGrowthMessage(),
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 20),

          Container(
            height: 40,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'Overview',
                        style: TextStyle(
                          color: Color(0xFF0175FF),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CustomerPerformanceScreen()),
                      );
                    },
                    child: const Center(
                      child: Text(
                        'Analytics',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Sales Statistics Card
// Sales Statistics Card - Now Dynamic!
  Widget _buildSalesStatisticsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sales Statistics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              fontFamily: 'Poppins',
            ),
          ),

          const SizedBox(height: 4),

          Text(
            _chartTitle,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 20),

          // Dynamic Bar Chart
          _isLoadingStatistics
              ? _buildStatisticsLoadingState()
              : SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _monthlyData.take(6).map((monthData) {
                final month = monthData['month'] as int;
                final monthName = monthData['monthName'] as String;
                final revenue = (monthData['revenue'] as num?)?.toDouble() ??
                    0.0;

                // Calculate bar height (0 to 1 scale)
                final height = _maxRevenue > 0 ? revenue / _maxRevenue : 0.0;

                // Determine bar color based on revenue
                final color = _getBarColor(revenue);

                return _buildBar(height, monthName, revenue, color);
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // Dynamic Legend with real data
          _isLoadingStatistics
              ? _buildLegendLoadingState()
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Revenue Legend
              Row(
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
                  Text(
                    'Revenue: \$${((_yearlyComparison['currentYear']?['revenue'] ??
                        0) as num).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),

              // Growth Legend
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF952CFF),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Growth: ${((_yearlyComparison['revenueGrowth'] ??
                        0) as num).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: ((_yearlyComparison['revenueGrowth'] as num?)
                          ?.toDouble() ?? 0) >= 0
                          ? const Color(0xFF04CE00)
                          : const Color(0xFFF43F5E),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Optional: Year comparison summary
          if (!_isLoadingStatistics && _yearlyComparison.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(color: Colors.grey.shade300),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildComparisonItem(
                  label: '${_yearlyComparison['currentYearLabel']} Revenue',
                  value: '\$${((_yearlyComparison['currentYear']?['revenue'] ??
                      0) as num).toStringAsFixed(2)}',
                  color: const Color(0xFF0175FF),
                ),
                _buildComparisonItem(
                  label: '${_yearlyComparison['lastYearLabel']} Revenue',
                  value: '\$${((_yearlyComparison['lastYear']?['revenue'] ??
                      0) as num).toStringAsFixed(2)}',
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

// Dynamic Bar Builder
  Widget _buildBar(double height, String monthName, double revenue,
      Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bar with revenue tooltip
        Tooltip(
          message: '\$${revenue.toStringAsFixed(2)}',
          child: Container(
            width: 24,
            height: 100 * height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Month name
        Text(
          monthName,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        // Revenue value (optional small text)
        if (revenue > 0)
          Text(
            '\$${(revenue / 1000).toStringAsFixed(1)}k',
            style: TextStyle(
              fontSize: 9,
              color: Colors.grey.shade500,
            ),
          ),
      ],
    );
  }

// Helper to determine bar color based on revenue
  Color _getBarColor(double revenue) {
    if (revenue <= 0) return Colors.grey.shade300;

    // Color gradient based on revenue percentage of max
    if (revenue / _maxRevenue > 0.8)
      return const Color(0xFF0175FF); // Dark blue for high
    if (revenue / _maxRevenue > 0.5)
      return const Color(0xFF2D8CFF); // Medium blue
    if (revenue / _maxRevenue > 0.3)
      return const Color(0xFF5BA0FC); // Light blue
    return const Color(0xFFC893FD); // Purple for low
  }

// Comparison item widget
  Widget _buildComparisonItem(
      {required String label, required String value, required Color color}) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

// Loading state for statistics
  Widget _buildStatisticsLoadingState() {
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(6, (index) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 80 * (0.5 + (index % 3) * 0.2),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 30,
                height: 12,
                color: Colors.grey.shade200,
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLegendLoadingState() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 60, height: 12, color: Colors.grey.shade200),
        const SizedBox(width: 40),
        Container(width: 60, height: 12, color: Colors.grey.shade200),
      ],
    );
  }
}