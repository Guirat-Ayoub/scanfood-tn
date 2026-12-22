class FridgeItemModel {
  final int id;
  final int userId;
  final String name;
  final double quantity;
  final String unit;
  final DateTime? expirationDate;
  final DateTime createdAt;

  const FridgeItemModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.quantity,
    required this.unit,
    this.expirationDate,
    required this.createdAt,
  });

  factory FridgeItemModel.fromJson(Map<String, dynamic> json) {
    return FridgeItemModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      expirationDate:
          json['expiration_date'] != null
              ? DateTime.parse(json['expiration_date'] as String)
              : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'expiration_date': expirationDate?.toIso8601String().split('T').first,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
