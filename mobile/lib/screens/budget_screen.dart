import 'package:flutter/material.dart';

import '../models/budget_model.dart';
import '../models/budget_progress_model.dart';
import '../services/expense_service.dart';
import 'add_budget_screen.dart';
import 'edit_budget_screen.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final ExpenseService _expenseService = ExpenseService();

  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  late DateTime _selectedMonth;

  List<BudgetModel> _budgets = [];
  List<BudgetProgressModel> _progress = [];

  final Set<int> _deletingBudgets = {};

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _expenseService.getBudgets(
          year: _selectedMonth.year,
          month: _selectedMonth.month,
        ),
        _expenseService.getBudgetProgress(
          year: _selectedMonth.year,
          month: _selectedMonth.month,
        ),
      ]);

      if (!mounted) return;

      setState(() {
        _budgets = results[0] as List<BudgetModel>;
        _progress = results[1] as List<BudgetProgressModel>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openAddBudget() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => AddBudgetScreen(
              year: _selectedMonth.year,
              month: _selectedMonth.month,
            ),
      ),
    );

    if (result == true && mounted) {
      _loadBudgets();
    }
  }

  Future<void> _openEditBudget(BudgetModel budget) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditBudgetScreen(budget: budget)),
    );

    if (result == true && mounted) {
      _loadBudgets();
    }
  }

  Future<void> _deleteBudget(BudgetModel budget) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Budget'),
            content: Text(
              'Are you sure you want to delete the ${_formatCategory(budget.category)} budget?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deletingBudgets.add(budget.id));

    try {
      await _expenseService.deleteBudget(budget.id);

      if (!mounted) return;

      setState(() {
        _budgets.removeWhere((item) => item.id == budget.id);
        _progress.removeWhere((item) => item.budgetId == budget.id);
        _deletingBudgets.remove(budget.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Budget deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _deletingBudgets.remove(budget.id));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });

    _loadBudgets();
  }

  String get _monthLabel {
    return '${_months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  String _formatCategory(String category) {
    if (category == 'overall') return 'Overall Food Budget';

    return category[0].toUpperCase() + category.substring(1);
  }

  BudgetProgressModel? _getProgress(int budgetId) {
    for (final item in _progress) {
      if (item.budgetId == budgetId) return item;
    }

    return null;
  }

  Color _getAlertColor(String alertLevel) {
    switch (alertLevel) {
      case 'warning':
        return const Color(0xFFE5A000);
      case 'critical':
        return const Color(0xFFE87932);
      case 'exceeded':
        return const Color(0xFFD94A4A);
      default:
        return const Color(0xFF176B45);
    }
  }

  String _getAlertMessage(String alertLevel) {
    switch (alertLevel) {
      case 'warning':
        return 'You have used at least 75% of this budget';
      case 'critical':
        return 'You have used at least 90% of this budget';
      case 'exceeded':
        return 'You have exceeded this budget';
      default:
        return 'Your spending is within the budget';
    }
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => _changeMonth(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          _monthLabel,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF26372D),
          ),
        ),
        IconButton(
          onPressed: () => _changeMonth(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildBudgetCard(BudgetModel budget) {
    final progress = _getProgress(budget.id);

    if (progress == null) {
      return const SizedBox.shrink();
    }

    final alertColor = _getAlertColor(progress.alertLevel);
    final percentage = progress.usagePercentage;
    final progressValue = (percentage / 100).clamp(0.0, 1.0);
    final isDeleting = _deletingBudgets.contains(budget.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _formatCategory(budget.category),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF26372D),
                  ),
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: alertColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Spent',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              Text(
                '${progress.spentAmount.toStringAsFixed(3)} DT',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF26372D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 9,
              backgroundColor: const Color(0xFFE8F3EC),
              valueColor: AlwaysStoppedAnimation<Color>(alertColor),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Budget: ${progress.budgetAmount.toStringAsFixed(3)} DT',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              Text(
                'Remaining: ${progress.remainingAmount.toStringAsFixed(3)} DT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color:
                      progress.remainingAmount < 0
                          ? const Color(0xFFD94A4A)
                          : const Color(0xFF176B45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                progress.alertLevel == 'normal'
                    ? Icons.check_circle_outline
                    : Icons.warning_amber_rounded,
                size: 17,
                color: alertColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _getAlertMessage(progress.alertLevel),
                  style: TextStyle(fontSize: 11, color: alertColor),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: isDeleting ? null : () => _openEditBudget(budget),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF176B45),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: isDeleting ? null : () => _deleteBudget(budget),
                icon:
                    isDeleting
                        ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.delete_outline, size: 18),
                label: const Text('Delete'),
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              ),
            ],
          ),
        ],
      ),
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
                size: 45,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              const Text(
                'Could not load budgets',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadBudgets,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_budgets.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadBudgets,
        color: const Color(0xFF176B45),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 130),
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 65,
              color: Colors.black26,
            ),
            SizedBox(height: 16),
            Center(
              child: Text(
                'No budgets configured for this month',
                style: TextStyle(fontSize: 15, color: Colors.black54),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBudgets,
      color: const Color(0xFF176B45),
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [..._budgets.map(_buildBudgetCard)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F1),
        elevation: 0,
        title: const Text(
          'Food Budget',
          style: TextStyle(
            color: Color(0xFF26372D),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF26372D)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildMonthSelector(),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddBudget,
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Budget'),
      ),
    );
  }
}
