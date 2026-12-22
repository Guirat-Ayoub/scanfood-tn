class ExpenseMonthlyModel {
  final int year;
  final int month;
  final double total;

  ExpenseMonthlyModel({
    required this.year,
    required this.month,
    required this.total,
  });

  factory ExpenseMonthlyModel.fromJson(Map<String, dynamic> json) {
    return ExpenseMonthlyModel(
      year: int.parse(json['year'].toString()),
      month: int.parse(json['month'].toString()),
      total: double.parse(json['total'].toString()),
    );
  }
}
