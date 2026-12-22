import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/expense_category_model.dart';
import '../models/expense_evolution_model.dart';
import '../models/expense_model.dart';
import '../models/expense_monthly_model.dart';
import '../models/expense_summary_model.dart';
import '../services/expense_service.dart';

class ExpenseDashboardScreen extends StatefulWidget {
  const ExpenseDashboardScreen({super.key});

  @override
  State<ExpenseDashboardScreen> createState() => _ExpenseDashboardScreenState();
}

class _ExpenseDashboardScreenState extends State<ExpenseDashboardScreen> {
  final ExpenseService _expenseService = ExpenseService();

  ExpenseSummaryModel? _summary;
  List<ExpenseCategoryModel> _categories = [];
  List<ExpenseEvolutionModel> _evolution = [];
  List<ExpenseMonthlyModel> _monthly = [];
  List<ExpenseModel> _recentExpenses = [];

  bool _isLoading = true;
  String? _error;

  final List<Color> _chartColors = [
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.pink,
    Colors.amber,
  ];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final now = DateTime.now();
      final startDate = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(const Duration(days: 6));

      final results = await Future.wait([
        _expenseService.getExpenseSummary(),
        _expenseService.getExpensesByCategory(),
        _expenseService.getSpendingEvolution(
          startDate: startDate,
          endDate: now,
        ),
        _expenseService.getMonthlySpending(months: 6),
        _expenseService.getRecentExpenses(limit: 5),
      ]);

      if (!mounted) return;

      setState(() {
        _summary = results[0] as ExpenseSummaryModel;
        _categories = results[1] as List<ExpenseCategoryModel>;
        _evolution = results[2] as List<ExpenseEvolutionModel>;
        _monthly = results[3] as List<ExpenseMonthlyModel>;
        _recentExpenses = results[4] as List<ExpenseModel>;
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

  String _formatAmount(double amount) {
    return '${amount.toStringAsFixed(3)} DT';
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCategoryChart() {
    if (_categories.isEmpty) {
      return const Center(child: Text('No category data available'));
    }

    final total = _categories.fold<double>(0, (sum, item) => sum + item.total);

    if (total <= 0) {
      return const Center(child: Text('No spending data available'));
    }

    return Column(
      children: [
        SizedBox(
          height: 210,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 35,
              sections: List.generate(_categories.length, (index) {
                final item = _categories[index];
                final percentage = item.total / total * 100;

                return PieChartSectionData(
                  color: _chartColors[index % _chartColors.length],
                  value: item.total,
                  title: '${percentage.toStringAsFixed(1)}%',
                  radius: 75,
                  titleStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(_categories.length, (index) {
          final item = _categories[index];

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _chartColors[index % _chartColors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(item.category)),
                Text(
                  _formatAmount(item.total),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDailyChart() {
    if (_evolution.isEmpty) {
      return const Center(child: Text('No daily spending data available'));
    }

    final values = _evolution.map((item) => item.total).toList();
    final maxValue = values.reduce(math.max);
    final chartMaxY = maxValue <= 0 ? 10.0 : maxValue * 1.2;

    return SizedBox(
      height: 230,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: chartMaxY,
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: true),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 42),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 || index >= _evolution.length) {
                    return const SizedBox.shrink();
                  }

                  final date = _evolution[index].date;

                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      '${date.day}/${date.month}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                _evolution.length,
                (index) => FlSpot(index.toDouble(), _evolution[index].total),
              ),
              isCurved: true,
              color: Colors.green,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.green.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyChart() {
    if (_monthly.isEmpty) {
      return const Center(child: Text('No monthly spending data available'));
    }

    final maxValue = _monthly.map((item) => item.total).reduce(math.max);

    final chartMaxY = maxValue <= 0 ? 10.0 : maxValue * 1.2;

    return SizedBox(
      height: 230,
      child: BarChart(
        BarChartData(
          maxY: chartMaxY,
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 42),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 || index >= _monthly.length) {
                    return const SizedBox.shrink();
                  }

                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      _monthName(_monthly[index].month),
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(_monthly.length, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: _monthly[index].total,
                  color: Colors.blue,
                  width: 18,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(5),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildRecentExpenses() {
    if (_recentExpenses.isEmpty) {
      return const Center(child: Text('No recent transactions'));
    }

    return Column(
      children:
          _recentExpenses.map((expense) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                child: Icon(Icons.shopping_basket_outlined),
              ),
              title: Text(
                expense.productName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(expense.category),
              trailing: Text(
                _formatAmount(expense.totalAmount),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildDashboard() {
    if (_summary == null) {
      return const Center(child: Text('No dashboard data available'));
    }

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Food Expenses Dashboard',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Monitor and understand your food spending',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 22),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _buildSummaryCard(
                'Today',
                _formatAmount(_summary!.todayTotal),
                Icons.today,
                Colors.blue,
              ),
              _buildSummaryCard(
                'This week',
                _formatAmount(_summary!.weekTotal),
                Icons.calendar_view_week,
                Colors.orange,
              ),
              _buildSummaryCard(
                'This month',
                _formatAmount(_summary!.monthTotal),
                Icons.calendar_month,
                Colors.green,
              ),
              _buildSummaryCard(
                'Purchases',
                _summary!.purchaseCount.toString(),
                Icons.shopping_cart,
                Colors.purple,
              ),
              _buildSummaryCard(
                'Average purchase',
                _formatAmount(_summary!.averagePurchase),
                Icons.receipt_long,
                Colors.teal,
              ),
            ],
          ),
          const SizedBox(height: 28),
          _buildSectionTitle('All-time spending by category'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildCategoryChart(),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Daily spending'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildDailyChart(),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Monthly spending'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildMonthlyChart(),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Recent transactions'),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: _buildRecentExpenses(),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Dashboard'),
        actions: [
          IconButton(
            onPressed: _loadDashboard,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadDashboard,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
              : _buildDashboard(),
    );
  }
}
