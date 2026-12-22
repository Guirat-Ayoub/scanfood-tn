import 'expense_model.dart';

class ExpenseHistoryModel {
  final DateTime startDate;
  final DateTime endDate;
  final int totalCount;
  final double totalSpent;
  final List<ExpenseModel> expenses;

  ExpenseHistoryModel({
    required this.startDate,
    required this.endDate,
    required this.totalCount,
    required this.totalSpent,
    required this.expenses,
  });

  factory ExpenseHistoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseHistoryModel(
      startDate: DateTime.parse(json['start_date'].toString()),
      endDate: DateTime.parse(json['end_date'].toString()),
      totalCount: int.parse(json['total_count'].toString()),
      totalSpent: double.parse(json['total_spent'].toString()),
      expenses:
          (json['expenses'] as List)
              .map(
                (expense) =>
                    ExpenseModel.fromJson(expense as Map<String, dynamic>),
              )
              .toList(),
    );
  }
}
