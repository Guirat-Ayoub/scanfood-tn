class BudgetModel {
  final int id;
  final int userId;
  final int year;
  final int month;
  final String category;
  final double amount;
  final DateTime createdAt;
  final DateTime updatedAt;

  BudgetModel({
    required this.id,
    required this.userId,
    required this.year,
    required this.month,
    required this.category,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'],
      userId: json['user_id'],
      year: json['year'],
      month: json['month'],
      category: json['category'],
      amount: double.parse(json['amount'].toString()),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
