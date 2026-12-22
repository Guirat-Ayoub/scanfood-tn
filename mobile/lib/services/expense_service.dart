import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/expense_model.dart';
import '../models/expense_summary_model.dart';
import '../models/expense_category_model.dart';
import '../models/expense_evolution_model.dart';
import '../models/expense_monthly_model.dart';
import '../models/expense_comparison_model.dart';
import '../models/expense_history_model.dart';
import '../models/top_product_model.dart';
import '../models/budget_model.dart';
import '../models/budget_progress_model.dart';
import 'auth_service.dart';

class ExpenseService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  final AuthService _authService = AuthService();

  Future<String> _getToken() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('No authenticated session found.');
    }

    return token;
  }

  String _getErrorMessage(http.Response response) {
    try {
      final data = jsonDecode(response.body);

      if (data is Map<String, dynamic> && data['detail'] != null) {
        final detail = data['detail'];

        if (detail is List) {
          return detail
              .map((error) {
                if (error is Map<String, dynamic>) {
                  final location = error['loc']?.join(' â†’ ') ?? '';
                  final message = error['msg'] ?? 'Invalid value';
                  return '$location: $message';
                }
                return error.toString();
              })
              .join('\n');
        }

        return detail.toString();
      }
    } catch (_) {
      return response.body;
    }

    return 'Request failed with status ${response.statusCode}.';
  }

  Map<String, String> _authHeaders(String token) {
    return {'Authorization': 'Bearer $token'};
  }

  Future<List<ExpenseModel>> _getExpenseList(String endpoint) async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _authHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => ExpenseModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<ExpenseModel>> getExpenses() async {
    return _getExpenseList('/expenses');
  }

  Future<ExpenseSummaryModel> getExpenseSummary() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/expenses/analytics/summary'),
      headers: _authHeaders(token),
    );

    if (response.statusCode == 200) {
      return ExpenseSummaryModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<ExpenseCategoryModel>> getExpensesByCategory() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/expenses/analytics/categories'),
      headers: _authHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map(
            (item) =>
                ExpenseCategoryModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<ExpenseEvolutionModel>> getSpendingEvolution({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('$baseUrl/expenses/analytics/evolution').replace(
      queryParameters: {
        'start_date': startDate.toIso8601String().split('T').first,
        'end_date': endDate.toIso8601String().split('T').first,
      },
    );

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map(
            (item) =>
                ExpenseEvolutionModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<ExpenseMonthlyModel>> getMonthlySpending({int months = 6}) async {
    final token = await _getToken();

    final uri = Uri.parse(
      '$baseUrl/expenses/analytics/monthly',
    ).replace(queryParameters: {'months': months.toString()});

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map(
            (item) =>
                ExpenseMonthlyModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<ExpenseModel>> getRecentExpenses({int limit = 5}) async {
    return _getExpenseList('/expenses/analytics/recent?limit=$limit');
  }

  Future<ExpenseComparisonModel> compareMonthlySpending({
    required int year1,
    required int month1,
    required int year2,
    required int month2,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('$baseUrl/expenses/analytics/compare').replace(
      queryParameters: {
        'year1': year1.toString(),
        'month1': month1.toString(),
        'year2': year2.toString(),
        'month2': month2.toString(),
      },
    );

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      return ExpenseComparisonModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<ExpenseCategoryModel>> getTopCategories({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 5,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('$baseUrl/expenses/analytics/top-categories').replace(
      queryParameters: {
        'start_date': startDate.toIso8601String().split('T').first,
        'end_date': endDate.toIso8601String().split('T').first,
        'limit': limit.toString(),
      },
    );

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map(
            (item) =>
                ExpenseCategoryModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<TopProductModel>> getTopProducts({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 5,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('$baseUrl/expenses/analytics/top-products').replace(
      queryParameters: {
        'start_date': startDate.toIso8601String().split('T').first,
        'end_date': endDate.toIso8601String().split('T').first,
        'limit': limit.toString(),
      },
    );

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => TopProductModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<ExpenseModel>> getMostExpensivePurchases({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 5,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('$baseUrl/expenses/analytics/most-expensive').replace(
      queryParameters: {
        'start_date': startDate.toIso8601String().split('T').first,
        'end_date': endDate.toIso8601String().split('T').first,
        'limit': limit.toString(),
      },
    );

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => ExpenseModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<ExpenseHistoryModel> getExpenseHistory({
    required DateTime startDate,
    required DateTime endDate,
    int skip = 0,
    int limit = 20,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('$baseUrl/expenses/analytics/history').replace(
      queryParameters: {
        'start_date': startDate.toIso8601String().split('T').first,
        'end_date': endDate.toIso8601String().split('T').first,
        'skip': skip.toString(),
        'limit': limit.toString(),
      },
    );

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      return ExpenseHistoryModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<ExpenseModel> addExpense({
    int? productId,
    required String productName,
    required String category,
    required double quantity,
    required String unit,
    required double unitPrice,
    required DateTime purchaseDate,
    String source = 'manual',
  }) async {
    final token = await _getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/expenses'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'product_id': productId,
        'product_name': productName,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'unit_price': unitPrice,
        'purchase_date': purchaseDate.toIso8601String().split('T').first,
        'source': source,
      }),
    );

    if (response.statusCode == 201) {
      return ExpenseModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<ExpenseModel> updateExpense({
    required int expenseId,
    String? productName,
    String? category,
    double? quantity,
    String? unit,
    double? unitPrice,
    DateTime? purchaseDate,
  }) async {
    final token = await _getToken();

    final Map<String, dynamic> data = {};

    if (productName != null) data['product_name'] = productName;
    if (category != null) data['category'] = category;
    if (quantity != null) data['quantity'] = quantity;
    if (unit != null) data['unit'] = unit;
    if (unitPrice != null) data['unit_price'] = unitPrice;
    if (purchaseDate != null) {
      data['purchase_date'] = purchaseDate.toIso8601String().split('T').first;
    }

    final response = await http.put(
      Uri.parse('$baseUrl/expenses/$expenseId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return ExpenseModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    if (response.statusCode == 404) {
      throw Exception('Expense not found.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<void> deleteExpense(int expenseId) async {
    final token = await _getToken();

    final response = await http.delete(
      Uri.parse('$baseUrl/expenses/$expenseId'),
      headers: _authHeaders(token),
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    if (response.statusCode == 404) {
      throw Exception('Expense not found.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<BudgetModel>> getBudgets({
    required int year,
    required int month,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('$baseUrl/budgets').replace(
      queryParameters: {'year': year.toString(), 'month': month.toString()},
    );

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => BudgetModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<List<BudgetProgressModel>> getBudgetProgress({
    required int year,
    required int month,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('$baseUrl/budgets/progress').replace(
      queryParameters: {'year': year.toString(), 'month': month.toString()},
    );

    final response = await http.get(uri, headers: _authHeaders(token));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map(
            (item) =>
                BudgetProgressModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<BudgetModel> addBudget({
    required int year,
    required int month,
    required String category,
    required double amount,
  }) async {
    final token = await _getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/budgets'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'year': year,
        'month': month,
        'category': category,
        'amount': amount,
      }),
    );

    if (response.statusCode == 201) {
      return BudgetModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    if (response.statusCode == 409) {
      throw Exception('A budget already exists for this category and month.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<BudgetModel> updateBudget({
    required int budgetId,
    required double amount,
  }) async {
    final token = await _getToken();

    final response = await http.put(
      Uri.parse('$baseUrl/budgets/$budgetId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'amount': amount}),
    );

    if (response.statusCode == 200) {
      return BudgetModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    if (response.statusCode == 404) {
      throw Exception('Budget not found.');
    }

    throw Exception(_getErrorMessage(response));
  }

  Future<void> deleteBudget(int budgetId) async {
    final token = await _getToken();

    final response = await http.delete(
      Uri.parse('$baseUrl/budgets/$budgetId'),
      headers: _authHeaders(token),
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    if (response.statusCode == 404) {
      throw Exception('Budget not found.');
    }

    throw Exception(_getErrorMessage(response));
  }
}
