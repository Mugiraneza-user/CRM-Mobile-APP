class Product {
  int? id;
  final int userId;
  final String name;
  final String category;
  final double price;
  final double? costPrice;
  int stock;
  final int lowStockThreshold;
  final String? sku;
  final String? description;
  final String? imageUrl;
  final String? supplier;
  final String? barcode;
  final double? weight;
  final String? dimensions;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Product({
    this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.price,
    this.costPrice,
    required this.stock,
    this.lowStockThreshold = 10,
    this.sku,
    this.description,
    this.imageUrl,
    this.supplier,
    this.barcode,
    this.weight,
    this.dimensions,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  // Calculate profit margin
  double get profitMargin {
    if (costPrice == null || costPrice == 0) return 0;
    return ((price - costPrice!) / costPrice!) * 100;
  }

  // Check if stock is low
  bool get isLowStock => stock <= lowStockThreshold && stock > 0;

  // Check if out of stock
  bool get isOutOfStock => stock == 0;

  // Convert a Product into a Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'category': category,
      'price': price,
      'costPrice': costPrice,
      'stock': stock,
      'lowStockThreshold': lowStockThreshold,
      'sku': sku,
      'description': description,
      'imageUrl': imageUrl,
      'supplier': supplier,
      'barcode': barcode,
      'weight': weight,
      'dimensions': dimensions,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create a Product from a Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      userId: map['userId'] as int,
      name: map['name'] as String,
      category: map['category'] as String,
      price: map['price'] as double,
      costPrice: map['costPrice'] as double?,
      stock: map['stock'] as int,
      lowStockThreshold: map['lowStockThreshold'] as int? ?? 10,
      sku: map['sku'] as String?,
      description: map['description'] as String?,
      imageUrl: map['imageUrl'] as String?,
      supplier: map['supplier'] as String?,
      barcode: map['barcode'] as String?,
      weight: map['weight'] as double?,
      dimensions: map['dimensions'] as String?,
      isActive: (map['isActive'] as int?) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
    );
  }
}