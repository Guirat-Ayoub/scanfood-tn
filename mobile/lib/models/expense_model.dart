class ExpenseModel {
  final int id;
  final int? productId;
  final String productName;
  final String category;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double totalAmount;
  final DateTime purchaseDate;
  final String source;
  final DateTime? createdAt;

  ExpenseModel({
    required this.id,
    this.productId,
    required this.productName,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.totalAmount,
    required this.purchaseDate,
    required this.source,
    this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: int.parse(json['id'].toString()),
      productId:
          json['product_id'] == null
              ? null
              : int.parse(json['product_id'].toString()),
      productName: json['product_name'].toString(),
      category: json['category'].toString(),
      quantity: double.parse(json['quantity'].toString()),
      unit: json['unit'].toString(),
      unitPrice: double.parse(json['unit_price'].toString()),
      totalAmount: double.parse(json['total_amount'].toString()),
      purchaseDate: DateTime.parse(json['purchase_date'].toString()),
      source: json['source'].toString(),
      createdAt:
          json['created_at'] == null
              ? null
              : DateTime.parse(json['created_at'].toString()),
    );
  }
}
