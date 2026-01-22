class Lead {
  int? id;
  final String name;
  final String email;
  final String? phone;
  final String company;
  final double score;
  final String status;
  final String? notes;
  final DateTime createdAt;

  Lead({
    this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.company,
    required this.score,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  // Convert a Lead into a Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'score': score,
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Create a Lead from a Map
  factory Lead.fromMap(Map<String, dynamic> map) {
    return Lead(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String?,
      company: map['company'] as String,
      score: map['score'] as double,
      status: map['status'] as String,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}