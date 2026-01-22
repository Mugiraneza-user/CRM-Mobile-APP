class Customer {
  int? id;
  final int userId;
  final String name;
  final String? email;
  final String? phone;
  final String? company;
  final String? address;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Customer({
    this.id,
    required this.userId,
    required this.name,
    this.email,
    this.phone,
    this.company,
    this.address,
    this.status = 'active',
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'address': address,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as int?,
      userId: map['userId'] as int,
      name: map['name'] as String,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      company: map['company'] as String?,
      address: map['address'] as String?,
      status: map['status'] as String? ?? 'active',
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
    );
  }
}