import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/price_comparison_model.dart';

class PriceComparisonService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  Future<List<PriceComparisonModel>> comparePrices(String barcode) async {
    final url = Uri.parse(
      '$baseUrl/shops/compare/${Uri.encodeComponent(barcode)}',
    );

    try {
      debugPrint('========== PRICE COMPARISON ==========');
      debugPrint('REQUEST: $url');

      final response = await http.get(url);

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;

        final results =
            data
                .map(
                  (item) => PriceComparisonModel.fromJson(
                    item as Map<String, dynamic>,
                  ),
                )
                .toList();

        debugPrint('PARSED RESULTS: ${results.length}');
        debugPrint('======================================');

        return results;
      }

      if (response.statusCode == 404) {
        throw Exception('Product not found.');
      }

      if (response.statusCode == 400) {
        throw Exception('Invalid product barcode.');
      }

      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    } catch (error, stackTrace) {
      debugPrint('PRICE COMPARISON ERROR: $error');
      debugPrint('STACK TRACE: $stackTrace');
      rethrow;
    }
  }
}
