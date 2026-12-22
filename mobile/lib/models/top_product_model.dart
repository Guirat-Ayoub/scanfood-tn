class TopProductModel {
  final String productName;
  final double totalQuantity;
  final double totalSpent;
  final int purchaseCount;

  TopProductModel({
    required this.productName,
    required this.totalQuantity,
    required this.totalSpent,
    required this.purchaseCount,
  });

  factory TopProductModel.fromJson(Map<String, dynamic> json) {
    return TopProductModel(
      productName: json['product_name'].toString(),
      totalQuantity: double.parse(json['total_quantity'].toString()),
      totalSpent: double.parse(json['total_spent'].toString()),
      purchaseCount: int.parse(json['purchase_count'].toString()),
    );
  }
}
