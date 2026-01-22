import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/components/navigation_bar.dart';
import '/database/database_helper.dart';
import '/models/product.dart';

class ProductManagementScreen extends StatefulWidget {
  final String displayName;

  const ProductManagementScreen({super.key, required this.displayName});

  @override
  State<ProductManagementScreen> createState() => _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _loadProducts();
  }

  Future<int> _getCurrentUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userId') ?? 1; // Default to 1 if not found
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);

    try {
      final dbHelper = DatabaseHelper();
      final userId = await _getCurrentUserId();
      _products = await dbHelper.getProductsByUserId(userId);
    } catch (e) {
      print('Error loading products: $e');
      _products = [];
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stock Overview
                    _buildStockOverview(),

                    const SizedBox(height: 24),

                    // Product List Header
                    _buildProductListHeader(),

                    const SizedBox(height: 16),

                    // Products List
                    _buildProductsList(),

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
  Widget _buildHeader(BuildContext context) {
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
                'Product Management',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Manage inventory & products',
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
            child: IconButton(
              onPressed: () => _showAddProductDialog(context),
              icon: const Icon(
                Icons.add_rounded,
                color: Color(0xFF0175FF),
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Stock Overview Widget
  Widget _buildStockOverview() {
    if (_isLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final totalProducts = _products.length;
    final totalStock = _products.fold(0, (sum, product) => sum + product.stock);
    final lowStockProducts = _products.where((p) => p.isLowStock).length;
    final outOfStockProducts = _products.where((p) => p.isOutOfStock).length;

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
            'Stock Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStockMetric(
                  title: 'Total Products',
                  value: totalProducts.toString(),
                  icon: Icons.category_outlined,
                  color: const Color(0xFF0175FF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStockMetric(
                  title: 'Total Stock',
                  value: totalStock.toString(),
                  icon: Icons.inventory_outlined,
                  color: const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStockMetric(
                  title: 'Low Stock',
                  value: lowStockProducts.toString(),
                  icon: Icons.warning_amber_outlined,
                  color: const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStockMetric(
                  title: 'Out of Stock',
                  value: outOfStockProducts.toString(),
                  icon: Icons.error_outline,
                  color: const Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockMetric({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Product List Header Widget
  Widget _buildProductListHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'All Products',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
            fontFamily: 'Poppins',
          ),
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.filter_list_rounded, size: 16, color: Colors.grey),
                  SizedBox(width: 6),
                  Text(
                    'Filter',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.sort_rounded, size: 16, color: Colors.grey),
                  SizedBox(width: 6),
                  Text(
                    'Sort',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Products List Widget
  Widget _buildProductsList() {
    return Column(
      children: _products.map((product) {
        return _buildProductCard(product);
      }).toList(),
    );
  }

  Widget _buildProductCard(Product product) {
    final isLowStock = product.stock <= product.lowStockThreshold;
    final isOutOfStock = product.stock == 0;

    Color stockColor = const Color(0xFF10B981); // Green for good stock
    if (isOutOfStock) {
      stockColor = const Color(0xFFEF4444); // Red for out of stock
    } else if (isLowStock) {
      stockColor = const Color(0xFFF59E0B); // Orange for low stock
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _showEditProductDialog(context, product),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.grey.shade200,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Product Image/Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0175FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_rounded,
                    color: Color(0xFF0175FF),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),

                // Product Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: stockColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${product.stock} in stock',
                              style: TextStyle(
                                fontSize: 12,
                                color: stockColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Category and SKU
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              product.category,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'SKU: ${product.sku}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Price and Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => _showEditProductDialog(context, product),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.blue,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => _showDeleteConfirmation(context, product),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Add Product Dialog
  void _showAddProductDialog(BuildContext context) async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController categoryController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController stockController = TextEditingController();
    final TextEditingController skuController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: Colors.white,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF0175FF),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_circle_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Add New Product',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Form Content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildFormField(
                      controller: nameController,
                      label: 'Product Name',
                      icon: Icons.shopping_bag_outlined,
                      hint: 'Enter product name',
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      controller: categoryController,
                      label: 'Category',
                      icon: Icons.category_outlined,
                      hint: 'e.g., Electronics, Clothing',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFormField(
                            controller: priceController,
                            label: 'Price',
                            icon: Icons.attach_money_outlined,
                            hint: '0.00',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildFormField(
                            controller: stockController,
                            label: 'Stock',
                            icon: Icons.inventory_outlined,
                            hint: '0',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      controller: skuController,
                      label: 'SKU (Optional)',
                      icon: Icons.qr_code_outlined,
                      hint: 'Stock Keeping Unit',
                    ),
                  ],
                ),
              ),

              // Buttons
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (nameController.text.isNotEmpty &&
                              categoryController.text.isNotEmpty &&
                              priceController.text.isNotEmpty &&
                              stockController.text.isNotEmpty) {
                            try {
                              // Get current user ID
                              final userId = await _getCurrentUserId();
                              final newProduct = Product(
                                userId: userId,
                                name: nameController.text,
                                category: categoryController.text,
                                price: double.parse(priceController.text),
                                stock: int.parse(stockController.text),
                                // lowStockThreshold: 10,
                                sku: skuController.text.isNotEmpty ? skuController.text : 'SKU-${DateTime.now().millisecondsSinceEpoch}',
                                createdAt: DateTime.now(),
                              );
                              final dbHelper = DatabaseHelper();
                              await dbHelper.insertProduct(newProduct);

                              await _loadProducts();
                              Navigator.pop(context);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Product added successfully!'),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            } catch (e) {
                              print('Error adding product: $e');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Failed to add product. Please try again.'),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0175FF),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Add Product',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade500),
              prefixIcon: Icon(icon, color: const Color(0xFF0175FF)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Edit Product Dialog
  void _showEditProductDialog(BuildContext context, Product product) async {
    final TextEditingController nameController = TextEditingController(text: product.name);
    final TextEditingController categoryController = TextEditingController(text: product.category);
    final TextEditingController priceController = TextEditingController(text: product.price.toString());
    final TextEditingController stockController = TextEditingController(text: product.stock.toString());
    final TextEditingController skuController = TextEditingController(text: product.sku ?? '');

    bool isSaving = false;

          showDialog(
          context: context,
          builder: (context) => StatefulBuilder(
          builder: (context, setState) {
          return Dialog(
          shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
    ),
    backgroundColor: Colors.white,
    child: Container(
    constraints: const BoxConstraints(maxWidth: 500),
    child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
    // Header
            Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
            color: const Color(0xFF10B981),
            borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
    ),
    boxShadow: [
    BoxShadow(
    color: Colors.green.withOpacity(0.3),
    blurRadius: 10,
    offset: const Offset(0, 4),
            ),
          ],
         ),
          child: Row(
          children: [
          Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
    ),
    child: const Icon(
    Icons.edit_outlined,
    color: Colors.white,
    size: 24,
          ),
    ),
    const SizedBox(width: 16),
                  Expanded(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  const Text(
                  'Edit Product',
                  style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: 'Poppins',
                    ),
                ),
                      const SizedBox(height: 4),
                      Text(
                      'Update product details',
                      style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                   ),
                 ],
              ),
        ),
    ],
    ),
    ),

    // Form Content
          Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
          children: [
          _buildFormField(
          controller: nameController,
          label: 'Product Name',
          icon: Icons.shopping_bag_outlined,
          hint: 'Enter product name',
          enabled: !isSaving,
    ),
          const SizedBox(height: 16),
          _buildFormField(
          controller: categoryController,
          label: 'Category',
          icon: Icons.category_outlined,
          hint: 'e.g., Electronics, Clothing',
          enabled: !isSaving,
    ),
            const SizedBox(height: 16),
            Row(
                 children: [
                    Expanded(
                                child: _buildFormField(
                                   controller: priceController,
                                   label: 'Price',
                                 icon: Icons.attach_money_outlined,
                                   hint: '0.00',
                                   keyboardType: TextInputType.number,
                               enabled: !isSaving,
        ),
    ),
                const SizedBox(width: 16),
                Expanded(
                      child: _buildFormField(
                      controller: stockController,
                      label: 'Stock',
                      icon: Icons.inventory_outlined,
                      hint: '0',
                      keyboardType: TextInputType.number,
                      enabled: !isSaving,
                ),
              ),
                      ],
          ),
                  const SizedBox(height: 16),
                  _buildFormField(
                  controller: skuController,
                  label: 'SKU',
                  icon: Icons.qr_code_outlined,
                  hint: 'Stock Keeping Unit',
                  enabled: !isSaving,
                  ),
               ] ,
             ),
           ),

    // Buttons
                  Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                  ),
    ),
                child: Row(
                children: [
                Expanded(
                child: OutlinedButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                ),
    side: BorderSide(color: Colors.grey.shade300),
    ),
    child: const Text(
    'Cancel',
    style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.grey,
    ),
    ),
    ),
    ),
    const SizedBox(width: 16),
    Expanded(
    child: ElevatedButton(
    onPressed: isSaving ? null : () async {
    if (nameController.text.isNotEmpty &&
    categoryController.text.isNotEmpty &&
    priceController.text.isNotEmpty &&
    stockController.text.isNotEmpty) {

    try {
    setState(() => isSaving = true);

    // Get current user ID
    final userId = await _getCurrentUserId();

    // Create updated product
                      final updatedProduct = Product(
                      id: product.id,
                      userId: userId,
                      name: nameController.text,
                      category: categoryController.text,
                      price: double.parse(priceController.text),
                      stock: int.parse(stockController.text),
                      lowStockThreshold: product.lowStockThreshold,
                      sku: skuController.text,
                      description: product.description,
                      imageUrl: product.imageUrl,
                      costPrice: product.costPrice,
                      supplier: product.supplier,
                      barcode: product.barcode,
                      weight: product.weight,
                      dimensions: product.dimensions,
                      isActive: product.isActive,
                      createdAt: product.createdAt,
                      updatedAt: DateTime.now(),
    );

                                                                          // Update in database
                                                                          final dbHelper = DatabaseHelper();
                                                                          await dbHelper.updateProduct(updatedProduct);

                                                                          // Refresh the product list
                                                                          await _loadProducts();

                                                                          if (!mounted) return;
                                                                          Navigator.pop(context);

                                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                                          SnackBar(
                                                                          content: const Text('Product updated successfully!'),
                                                                          backgroundColor: Colors.green,
                                                                          behavior: SnackBarBehavior.floating,
                                                                          shape: RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.circular(12),
                                                                          ),
                                                                          ),
                                                                          );
                                                                          } catch (e) {
                                                                          if (!mounted) return;
                                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                                          SnackBar(
                                                                          content: Text('Error updating product: $e'),
                                                                          backgroundColor: Colors.red,
                                                                          ),
                                                                          );
                                                                          } finally {
                                                                          if (!mounted) return;
                                                                          setState(() => isSaving = false);
                                                                          }
                                                                          }
                                                                          },
                                                                          style: ElevatedButton.styleFrom(
                                                                          backgroundColor: const Color(0xFF10B981),
                                                                          padding: const EdgeInsets.symmetric(vertical: 16),
                                                                          shape: RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.circular(12),
                                                                          ),
                                                                          ),
                                                                          child: isSaving
                                                                          ? const SizedBox(
                                                                          width: 24,
                                                                          height: 24,
                                                                          child: CircularProgressIndicator(
                                                                          color: Colors.white,
                                                                          strokeWidth: 2,
                                                                          ),
                                                                          )
                                                        : const Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                    Icon(Icons.save_outlined, size: 20),
                                                    SizedBox(width: 8),
                                                    Text(
                                                    'Save Changes',
                                                    style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                    ),
                                                 ),
                                              ],
                                         ),
                                      ),
                                    ),
                                  ],
                               ),
                          ),
                        ],
                   ),
                ),
              );
           },
         ),
       );
    }

  // Delete Confirmation Dialog
  void _showDeleteConfirmation(BuildContext context, Product product) {
    bool isDeleting = false;

    showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
    builder: (context, setState) {
    return Dialog(
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(24),
    ),
    backgroundColor: Colors.white,
    child: Container(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
    // Header
    Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
    color: const Color(0xFFEF4444),
    borderRadius: const BorderRadius.only(
    topLeft: Radius.circular(24),
    topRight: Radius.circular(24),
    ),
    boxShadow: [
    BoxShadow(
    color: Colors.red.withOpacity(0.3),
    blurRadius: 10,
    offset: const Offset(0, 4),
    ),
    ],
    ),
    child: Row(
    children: [
    Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.2),
    borderRadius: BorderRadius.circular(12),
    ),
    child: const Icon(
    Icons.delete_outline,
    color: Colors.white,
    size: 24,
    ),
    ),
    const SizedBox(width: 16),
    const Expanded(
    child: Text(
    'Delete Product',
    style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    fontFamily: 'Poppins',
    ),
    ),
    ),
    ],
    ),
    ),

    // Content
    Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
    children: [
    Container(
    width: 80,
    height: 80,
    decoration: BoxDecoration(
    color: Colors.red.shade50,
    shape: BoxShape.circle,
    ),
    child: Icon(
    isDeleting ? Icons.hourglass_empty : Icons.warning_amber_rounded,
    color: Colors.red,
    size: 40,
    ),
    ),
    const SizedBox(height: 20),
    Text(
    isDeleting ? 'Deleting...' : 'Are you sure?',
    style: const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: Colors.black87,
    ),
    ),
    const SizedBox(height: 12),
    Text(
    isDeleting
    ? 'Please wait while we delete "${product.name}"...'
        : 'You are about to delete "${product.name}". This action cannot be undone.',
    textAlign: TextAlign.center,
    style: TextStyle(
    fontSize: 15,
    color: Colors.grey.shade600,
    height: 1.5,
    ),
    ),
    ],
    ),
    ),

    // Buttons
    Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
    color: Colors.grey.shade50,
    borderRadius: const BorderRadius.only(
    bottomLeft: Radius.circular(24),
    bottomRight: Radius.circular(24),
    ),
    ),
    child: Row(
    children: [
    Expanded(
    child: OutlinedButton(
    onPressed: isDeleting ? null : () => Navigator.pop(context),
    style: OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    ),
    side: BorderSide(color: Colors.grey.shade300),
    ),
    child: const Text(
    'Cancel',
    style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.grey,
    ),
    ),
    ),
    ),
    const SizedBox(width: 16),
    Expanded(
    child: ElevatedButton(
    onPressed: isDeleting ? null : () async {
    try {
    setState(() => isDeleting = true);

    // Get current user ID
    final userId = await _getCurrentUserId();

    // Soft delete from database
    final dbHelper = DatabaseHelper();
    await dbHelper.deleteProduct(product.id!, userId);

    // Refresh the product list
    await _loadProducts();

    if (!mounted) return;
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
    content: const Text('Product deleted successfully!'),
    backgroundColor: Colors.green, // Changed to green since it's soft delete
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    ),
    ),
    );
    } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
    content: Text('Error deleting product: $e'),
    backgroundColor: Colors.red,
    ),
    );
    }
    },
    style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFFEF4444),
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    ),
    ),
    child: isDeleting
    ? const SizedBox(
    width: 24,
    height: 24,
    child: CircularProgressIndicator(
    color: Colors.white,
    strokeWidth: 2,
    ),
    )
        : const Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    Icon(Icons.delete_outline, size: 20),
    SizedBox(width: 8),
    Text(
    'Delete',
    style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    ),
    ),
    ],
    ),
    ),
    ),
    ],
    ),
    ),
    ],
    ),
    ),
    );
    },
    ),
    );
    }
}

