class ExpenseComparisonPeriod {
  final int year;
  final int month;
  final double total;

  const ExpenseComparisonPeriod({
    required this.year,
    required this.month,
    required this.total,
  });

  factory ExpenseComparisonPeriod.fromJson(Map<String, dynamic> json) {
    return ExpenseComparisonPeriod(
      year: json['year'] as int,
      month: json['month'] as int,
      total: double.parse(json['total'].toString()),
    );
  }
}

class ExpenseComparisonModel {
  final ExpenseComparisonPeriod firstPeriod;
  final ExpenseComparisonPeriod secondPeriod;
  final double difference;
  final double? percentageChange;

  const ExpenseComparisonModel({
    required this.firstPeriod,
    required this.secondPeriod,
    required this.difference,
    required this.percentageChange,
  });

  factory ExpenseComparisonModel.fromJson(Map<String, dynamic> json) {
    return ExpenseComparisonModel(
      firstPeriod: ExpenseComparisonPeriod.fromJson(
        json['first_period'] as Map<String, dynamic>,
      ),
      secondPeriod: ExpenseComparisonPeriod.fromJson(
        json['second_period'] as Map<String, dynamic>,
      ),
      difference: double.parse(json['difference'].toString()),
      percentageChange:
          json['percentage_change'] == null
              ? null
              : double.parse(json['percentage_change'].toString()),
    );
  }
}
