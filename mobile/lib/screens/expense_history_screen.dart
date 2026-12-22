import 'package:flutter/material.dart';

import '../models/expense_category_model.dart';
import '../models/expense_history_model.dart';
import '../models/expense_model.dart';
import '../models/top_product_model.dart';
import '../services/expense_service.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  final ExpenseService _expenseService = ExpenseService();

  late DateTime _startDate;
  late DateTime _endDate;

  List<ExpenseCategoryModel> _topCategories = [];
  List<TopProductModel> _topProducts = [];
  List<ExpenseModel> _mostExpensive = [];
  List<ExpenseModel> _historyExpenses = [];

  ExpenseHistoryModel? _history;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  int _historySkip = 0;
  final int _historyLimit = 20;
  bool _hasMore = false;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month, now.day);

    _loadData();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatAmount(double amount) {
    return '${amount.toStringAsFixed(3)} DT';
  }

  String _formatCategory(String category) {
    if (category.isEmpty) return category;
    return category[0].toUpperCase() + category.substring(1);
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _historySkip = 0;
      _historyExpenses = [];
    });

    try {
      final results = await Future.wait([
        _expenseService.getTopCategories(
          startDate: _startDate,
          endDate: _endDate,
        ),
        _expenseService.getTopProducts(
          startDate: _startDate,
          endDate: _endDate,
        ),
        _expenseService.getMostExpensivePurchases(
          startDate: _startDate,
          endDate: _endDate,
        ),
        _expenseService.getExpenseHistory(
          startDate: _startDate,
          endDate: _endDate,
          skip: 0,
          limit: _historyLimit,
        ),
      ]);

      if (!mounted) return;

      final history = results[3] as ExpenseHistoryModel;

      setState(() {
        _topCategories = results[0] as List<ExpenseCategoryModel>;
        _topProducts = results[1] as List<TopProductModel>;
        _mostExpensive = results[2] as List<ExpenseModel>;
        _history = history;
        _historyExpenses = history.expenses;
        _historySkip = history.expenses.length;
        _hasMore = _historySkip < history.totalCount;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await _expenseService.getExpenseHistory(
        startDate: _startDate,
        endDate: _endDate,
        skip: _historySkip,
        limit: _historyLimit,
      );

      if (!mounted) return;

      setState(() {
        _historyExpenses.addAll(result.expenses);
        _historySkip += result.expenses.length;
        _hasMore = _historySkip < result.totalCount;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingMore = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _selectDateRange() async {
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF176B45),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF26372D),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      _startDate = DateTime(
        selected.start.year,
        selected.start.month,
        selected.start.day,
      );
      _endDate = DateTime(
        selected.end.year,
        selected.end.month,
        selected.end.day,
      );
    });

    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F1),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF26372D)),
        title: const Text(
          'Spending History',
          style: TextStyle(
            color: Color(0xFF26372D),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF176B45)),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF176B45),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDateRangeCard(),
          const SizedBox(height: 16),
          _buildSummaryCard(),
          const SizedBox(height: 24),
          _buildSectionTitle('Top Spending Categories'),
          const SizedBox(height: 12),
          _buildTopCategories(),
          const SizedBox(height: 24),
          _buildSectionTitle('Top Products'),
          const SizedBox(height: 12),
          _buildTopProducts(),
          const SizedBox(height: 24),
          _buildSectionTitle('Most Expensive Purchases'),
          const SizedBox(height: 12),
          _buildMostExpensive(),
          const SizedBox(height: 24),
          _buildSectionTitle('Transaction History'),
          const SizedBox(height: 12),
          _buildTransactionHistory(),
          if (_hasMore) ...[
            const SizedBox(height: 12),
            Center(
              child: OutlinedButton(
                onPressed: _isLoadingMore ? null : _loadMore,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF176B45),
                ),
                child:
                    _isLoadingMore
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Text('Load More'),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDateRangeCard() {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.10)),
      ),
      child: ListTile(
        onTap: _selectDateRange,
        leading: const Icon(
          Icons.calendar_month_outlined,
          color: Color(0xFF176B45),
        ),
        title: const Text(
          'Selected Period',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF26372D),
          ),
        ),
        subtitle: Text(
          '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
          style: const TextStyle(color: Colors.black54),
        ),
        trailing: const Icon(
          Icons.edit_calendar_outlined,
          color: Color(0xFF176B45),
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final total = _history?.totalSpent ?? 0;
    final count = _history?.totalCount ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF176B45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Spending',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            _formatAmount(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '$count purchases',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF26372D),
      ),
    );
  }

  Widget _buildTopCategories() {
    if (_topCategories.isEmpty) {
      return _buildEmptyMessage('No category data for this period.');
    }

    return Column(
      children:
          _topCategories.map((item) {
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F3EC),
                  child: Icon(
                    Icons.category_outlined,
                    color: Color(0xFF176B45),
                  ),
                ),
                title: Text(
                  _formatCategory(item.category),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF26372D),
                  ),
                ),
                trailing: Text(
                  _formatAmount(item.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF176B45),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildTopProducts() {
    if (_topProducts.isEmpty) {
      return _buildEmptyMessage('No product data for this period.');
    }

    return Column(
      children:
          _topProducts.map((item) {
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F3EC),
                  child: Icon(
                    Icons.shopping_basket_outlined,
                    color: Color(0xFF176B45),
                  ),
                ),
                title: Text(
                  item.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF26372D),
                  ),
                ),
                subtitle: Text(
                  '${item.totalQuantity} units · ${item.purchaseCount} purchases',
                ),
                trailing: Text(
                  _formatAmount(item.totalSpent),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF176B45),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildMostExpensive() {
    if (_mostExpensive.isEmpty) {
      return _buildEmptyMessage('No purchases found for this period.');
    }

    return Column(
      children:
          _mostExpensive.map((expense) {
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF0E5),
                  child: Icon(Icons.trending_up, color: Colors.deepOrange),
                ),
                title: Text(
                  expense.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF26372D),
                  ),
                ),
                subtitle: Text(_formatDate(expense.purchaseDate)),
                trailing: Text(
                  _formatAmount(expense.totalAmount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF176B45),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildTransactionHistory() {
    if (_historyExpenses.isEmpty) {
      return _buildEmptyMessage('No transactions found for this period.');
    }

    return Column(
      children:
          _historyExpenses.map((expense) {
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F3EC),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    color: Color(0xFF176B45),
                  ),
                ),
                title: Text(
                  expense.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF26372D),
                  ),
                ),
                subtitle: Text(
                  '${_formatCategory(expense.category)} · '
                  '${_formatDate(expense.purchaseDate)}',
                ),
                trailing: Text(
                  _formatAmount(expense.totalAmount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF176B45),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildEmptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.black54),
      ),
    );
  }
}
