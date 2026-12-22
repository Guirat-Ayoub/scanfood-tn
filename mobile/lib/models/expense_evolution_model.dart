class ExpenseEvolutionModel {
  final DateTime date;
  final double total;

  ExpenseEvolutionModel({required this.date, required this.total});

  factory ExpenseEvolutionModel.fromJson(Map<String, dynamic> json) {
    return ExpenseEvolutionModel(
      date: DateTime.parse(json['date'].toString()),
      total: double.parse(json['total'].toString()),
    );
  }
}
