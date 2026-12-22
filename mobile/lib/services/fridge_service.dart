import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/fridge_item_model.dart';
import 'auth_service.dart';

class FridgeService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  final AuthService _authService = AuthService();

  Future<String> _getToken() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('No authenticated session found.');
    }

    return token;
  }

  Future<List<FridgeItemModel>> getFridgeItems() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/fridge/'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => FridgeItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception('Unable to retrieve fridge items.');
  }

  Future<FridgeItemModel> addFridgeItem({
    required String name,
    required double quantity,
    required String unit,
    DateTime? expirationDate,
  }) async {
    final token = await _getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/fridge/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'expiration_date': expirationDate?.toIso8601String().split('T').first,
      }),
    );

    if (response.statusCode == 201) {
      return FridgeItemModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception('Unable to add fridge item.');
  }

  Future<FridgeItemModel> updateFridgeItem({
    required int itemId,
    required String name,
    required double quantity,
    required String unit,
    DateTime? expirationDate,
  }) async {
    final token = await _getToken();

    final response = await http.put(
      Uri.parse('$baseUrl/fridge/$itemId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'expiration_date': expirationDate?.toIso8601String().split('T').first,
      }),
    );

    if (response.statusCode == 200) {
      return FridgeItemModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    if (response.statusCode == 404) {
      throw Exception('Fridge item not found.');
    }

    throw Exception('Unable to update fridge item.');
  }

  Future<void> deleteFridgeItem(int itemId) async {
    final token = await _getToken();

    final response = await http.delete(
      Uri.parse('$baseUrl/fridge/$itemId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    if (response.statusCode == 404) {
      throw Exception('Fridge item not found.');
    }

    throw Exception('Unable to delete fridge item.');
  }
}
