import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class ScanHistoryService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  final AuthService _authService = AuthService();

  Future<void> recordScan(String barcode) async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('No authenticated session found.');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/scan-history/$barcode'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    final data = jsonDecode(response.body);
    throw Exception(data['detail'] ?? 'Unable to record scan.');
  }

  Future<List<Map<String, dynamic>>> getScanHistory() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('No authenticated session found.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/scan-history'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception('Unable to retrieve scan history.');
  }

  Future<void> clearScanHistory() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('No authenticated session found.');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/scan-history'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception('Unable to clear scan history.');
  }
}
