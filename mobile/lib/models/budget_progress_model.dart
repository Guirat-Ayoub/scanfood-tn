class BudgetProgressModel {
  final int budgetId;
  final int year;
  final int month;
  final String category;
  final double budgetAmount;
  final double spentAmount;
  final double remainingAmount;
  final double usagePercentage;
  final String alertLevel;

  BudgetProgressModel({
    required this.budgetId,
    required this.year,
    required this.month,
    required this.category,
    required this.budgetAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usagePercentage,
    required this.alertLevel,
  });

  factory BudgetProgressModel.fromJson(Map<String, dynamic> json) {
    return BudgetProgressModel(
      budgetId: json['budget_id'],
      year: json['year'],
      month: json['month'],
      category: json['category'],
      budgetAmount: double.parse(json['budget_amount'].toString()),
      spentAmount: double.parse(json['spent_amount'].toString()),
      remainingAmount: double.parse(json['remaining_amount'].toString()),
      usagePercentage: double.parse(json['usage_percentage'].toString()),
      alertLevel: json['alert_level'],
    );
  }
}
