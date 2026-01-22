class Sale {
  int? id;
  final int userId;
  final int customerId;
  final String saleNumber;
  final double totalAmount;
  final double taxAmount;
  final double discountAmount;
  final double finalAmount;
  final String paymentMethod;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  List<SaleItem> items = [];

  Sale({
    this.id,
    required this.userId,
    required this.customerId,
    required this.saleNumber,
    required this.totalAmount,
    this.taxAmount = 0,
    this.discountAmount = 0,
    required this.finalAmount,
    this.paymentMethod = 'cash',
    this.status = 'completed',
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'customerId': customerId,
      'saleNumber': saleNumber,
      'totalAmount': totalAmount,
      'taxAmount': taxAmount,
      'discountAmount': discountAmount,
      'finalAmount': finalAmount,
      'paymentMethod': paymentMethod,
      'status': status,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as int?,
      userId: map['userId'] as int,
      customerId: map['customerId'] as int,
      saleNumber: map['saleNumber'] as String,
      totalAmount: map['totalAmount'] as double,
      taxAmount: map['taxAmount'] as double? ?? 0,
      discountAmount: map['discountAmount'] as double? ?? 0,
      finalAmount: map['finalAmount'] as double,
      paymentMethod: map['paymentMethod'] as String? ?? 'cash',
      status: map['status'] as String? ?? 'completed',
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
    );
  }
}

class SaleItem {
  int? id;
  final int saleId;
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  SaleItem({
    this.id,
    required this.saleId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'saleId': saleId,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
    };
  }

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    return SaleItem(
      id: map['id'] as int?,
      saleId: map['saleId'] as int,
      productId: map['productId'] as int,
      productName: map['productName'] as String,
      quantity: map['quantity'] as int,
      unitPrice: map['unitPrice'] as double,
      totalPrice: map['totalPrice'] as double,
    );
  }
}