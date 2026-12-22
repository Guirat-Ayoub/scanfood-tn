class PriceComparisonModel {
  final int shopId;
  final String shopName;
  final String? address;
  final String? city;
  final double price;
  final String currency;
  final DateTime recordedAt;

  const PriceComparisonModel({
    required this.shopId,
    required this.shopName,
    this.address,
    this.city,
    required this.price,
    required this.currency,
    required this.recordedAt,
  });

  factory PriceComparisonModel.fromJson(Map<String, dynamic> json) {
    return PriceComparisonModel(
      shopId: int.parse(json['shop_id'].toString()),
      shopName: json['shop_name'].toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      price: double.parse(json['price'].toString()),
      currency: json['currency'].toString(),
      recordedAt: DateTime.parse(json['recorded_at'].toString()),
    );
  }
}
