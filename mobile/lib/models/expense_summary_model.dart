class ExpenseSummaryModel {
  final double todayTotal;
  final double weekTotal;
  final double monthTotal;
  final int purchaseCount;
  final double averagePurchase;

  ExpenseSummaryModel({
    required this.todayTotal,
    required this.weekTotal,
    required this.monthTotal,
    required this.purchaseCount,
    required this.averagePurchase,
  });

  factory ExpenseSummaryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseSummaryModel(
      todayTotal: double.parse(json['today_total'].toString()),
      weekTotal: double.parse(json['week_total'].toString()),
      monthTotal: double.parse(json['month_total'].toString()),
      purchaseCount: int.parse(json['purchase_count'].toString()),
      averagePurchase: double.parse(json['average_purchase'].toString()),
    );
  }
}
