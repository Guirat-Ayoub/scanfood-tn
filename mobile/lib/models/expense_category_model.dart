class ExpenseCategoryModel {
  final String category;
  final double total;

  ExpenseCategoryModel({required this.category, required this.total});

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      category: json['category'].toString(),
      total: double.parse(json['total'].toString()),
    );
  }
}
