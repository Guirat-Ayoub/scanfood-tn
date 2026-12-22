import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  Future<ProductModel> getProductByBarcode(String barcode) async {
    final url = Uri.parse('$baseUrl/products/$barcode');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      return ProductModel.fromJson(data);
    }

    if (response.statusCode == 404) {
      throw Exception('Product not found.');
    }

    if (response.statusCode == 400) {
      throw Exception('Invalid barcode.');
    }

    throw Exception('Unable to retrieve product information.');
  }
}
