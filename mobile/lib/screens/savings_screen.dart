import 'package:flutter/material.dart';

import '../models/expense_summary_model.dart';
import '../models/expense_category_model.dart';
import '../models/price_comparison_model.dart';
import '../services/expense_service.dart';
import '../services/price_comparison_service.dart';
import '../services/scan_history_service.dart';
import '../theme/app_colors.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  final ExpenseService _expenseService = ExpenseService();
  final ScanHistoryService _historyService = ScanHistoryService();
  final PriceComparisonService _priceService = PriceComparisonService();

  late Future<_SavingsDashboardData> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  Future<_SavingsDashboardData> _loadDashboard() async {
    ExpenseSummaryModel? summary;
    List<ExpenseCategoryModel> categories = [];

    try {
      summary = await _expenseService.getExpenseSummary();
    } catch (_) {}

    try {
      categories = await _expenseService.getExpensesByCategory();
    } catch (_) {}

    List<Map<String, dynamic>> history = [];

    try {
      history = await _historyService.getScanHistory();
    } catch (_) {}

    final uniqueProducts = <String, Map<String, dynamic>>{};

    for (final item in history) {
      final barcode = item['barcode']?.toString();

      if (barcode == null || barcode.isEmpty) continue;

      uniqueProducts.putIfAbsent(barcode, () => item);

      if (uniqueProducts.length >= 10) break;
    }

    final products = uniqueProducts.entries.toList();

    final comparisonResults = await Future.wait(
      products.map((entry) async {
        try {
          final prices = await _priceService.comparePrices(entry.key);

          return _ProductPriceData(
            barcode: entry.key,
            productName:
                entry.value['product_name']?.toString() ?? 'Unknown product',
            prices: prices,
          );
        } catch (_) {
          return _ProductPriceData(
            barcode: entry.key,
            productName:
                entry.value['product_name']?.toString() ?? 'Unknown product',
            prices: [],
          );
        }
      }),
    );

    final opportunities = <_SavingsOpportunity>[];

    for (final product in comparisonResults) {
      final groups = <String, List<PriceComparisonModel>>{};

      for (final price in product.prices) {
        groups.putIfAbsent(price.currency, () => []).add(price);
      }

      for (final entry in groups.entries) {
        if (entry.value.length < 2) continue;

        entry.value.sort((a, b) => a.price.compareTo(b.price));

        final cheapest = entry.value.first;
        final mostExpensive = entry.value.last;
        final difference = mostExpensive.price - cheapest.price;

        if (difference <= 0) continue;

        opportunities.add(
          _SavingsOpportunity(
            productName: product.productName,
            barcode: product.barcode,
            currency: entry.key,
            potentialSavings: difference,
            cheapestShop: cheapest.shopName,
            cheapestPrice: cheapest.price,
            shopCount: entry.value.length,
          ),
        );
      }
    }

    opportunities.sort(
      (a, b) => b.potentialSavings.compareTo(a.potentialSavings),
    );

    return _SavingsDashboardData(
      summary: summary,
      categories: categories,
      opportunities: opportunities,
      scannedProductCount: uniqueProducts.length,
    );
  }

  void _refresh() {
    setState(() {
      _dashboardFuture = _loadDashboard();
    });
  }

  String _formatAmount(double amount) => amount.toStringAsFixed(3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Smart Savings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<_SavingsDashboardData>(
        future: _dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.darkGreen),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          final data = snapshot.data;

          if (data == null) {
            return _buildErrorState();
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            color: AppColors.darkGreen,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                _buildIntro(),
                const SizedBox(height: 22),
                _buildOpportunitySummary(data),
                const SizedBox(height: 28),
                _buildSectionTitle(
                  'Price-saving opportunities',
                  'Compare shops and find the lowest recorded price.',
                ),
                const SizedBox(height: 14),
                if (data.opportunities.isEmpty)
                  _buildEmptyOpportunities()
                else
                  ...data.opportunities.take(10).map(_buildOpportunityCard),
                const SizedBox(height: 28),
                _buildSectionTitle(
                  'Your food spending',
                  'Based on your recorded expenses.',
                ),
                const SizedBox(height: 14),
                _buildSpendingCard(data.summary),
                const SizedBox(height: 22),
                _buildCategorySection(data.categories),
                const SizedBox(height: 20),
                _buildDisclaimer(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkGreen, Color(0xFF26734B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.savings_outlined, color: Colors.white, size: 32),
          SizedBox(height: 15),
          Text(
            'Make every dinar count.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Discover better prices, compare shops, '
            'and understand your food spending.',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildOpportunitySummary(_SavingsDashboardData data) {
    final totals = <String, double>{};

    for (final opportunity in data.opportunities) {
      totals.update(
        opportunity.currency,
        (value) => value + opportunity.potentialSavings,
        ifAbsent: () => opportunity.potentialSavings,
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lightGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Potential savings found',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Price differences across your scanned products',
            style: TextStyle(color: Colors.black45, fontSize: 11),
          ),
          const SizedBox(height: 15),
          if (totals.isEmpty)
            const Text(
              'No comparable shop prices found yet.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  totals.entries.map((entry) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(
                        '${_formatAmount(entry.value)} ${entry.key}',
                        style: const TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    );
                  }).toList(),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.qr_code_scanner,
                size: 16,
                color: AppColors.darkGreen,
              ),
              const SizedBox(width: 7),
              Text(
                '${data.scannedProductCount} recent products checked',
                style: const TextStyle(color: Colors.black54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.darkGreen,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.black45, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildOpportunityCard(_SavingsOpportunity opportunity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEFEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                color: AppColors.darkGreen,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  opportunity.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF26372D),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.storefront_outlined,
                color: AppColors.darkGreen,
                size: 17,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Lowest recorded price: ${opportunity.cheapestShop}',
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ),
              Text(
                '${_formatAmount(opportunity.cheapestPrice)} ${opportunity.currency}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.savings_outlined,
                  color: AppColors.darkGreen,
                  size: 19,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Potential price difference',
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${_formatAmount(opportunity.potentialSavings)} ${opportunity.currency}',
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${opportunity.shopCount} recorded shop prices',
            style: const TextStyle(color: Colors.black45, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyOpportunities() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEFEA)),
      ),
      child: const Column(
        children: [
          Icon(Icons.storefront_outlined, size: 35, color: AppColors.darkGreen),
          SizedBox(height: 10),
          Text(
            'No savings opportunities yet',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Scan products and add shop prices to discover '
            'where you can get a better deal.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, height: 1.5, color: Colors.black45),
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingCard(ExpenseSummaryModel? summary) {
    if (summary == null) {
      return _buildUnavailableCard(
        'Expense analytics are currently unavailable.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEFEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This month',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 5),
          Text(
            '${_formatAmount(summary.monthTotal)} DT',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.darkGreen,
            ),
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildSmallMetric(
                  'Purchases',
                  summary.purchaseCount.toString(),
                ),
              ),
              Expanded(
                child: _buildSmallMetric(
                  'Average purchase',
                  '${_formatAmount(summary.averagePurchase)} DT',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.black45, fontSize: 10),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.darkGreen,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection(List<ExpenseCategoryModel> categories) {
    if (categories.isEmpty) {
      return _buildUnavailableCard('No spending categories available yet.');
    }

    final sorted = [...categories]..sort((a, b) => b.total.compareTo(a.total));

    final topCategories = sorted.take(4).toList();
    final maxTotal = topCategories.first.total;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEFEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top spending categories',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 17),
          ...topCategories.map((category) {
            final progress =
                maxTotal > 0
                    ? (category.total / maxTotal).clamp(0.0, 1.0)
                    : 0.0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${_formatAmount(category.total)} DT',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: AppColors.lightGreen,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildUnavailableCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEFEA)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.black54, fontSize: 12),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 16, color: Colors.grey),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Potential savings are estimates based on recorded price '
              'differences. They are not confirmed savings or money '
              'already saved. Shop prices may change.',
              style: TextStyle(color: Colors.grey, fontSize: 10, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: AppColors.darkGreen,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load Smart Savings.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _refresh, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _SavingsDashboardData {
  final ExpenseSummaryModel? summary;
  final List<ExpenseCategoryModel> categories;
  final List<_SavingsOpportunity> opportunities;
  final int scannedProductCount;

  const _SavingsDashboardData({
    required this.summary,
    required this.categories,
    required this.opportunities,
    required this.scannedProductCount,
  });
}

class _ProductPriceData {
  final String barcode;
  final String productName;
  final List<PriceComparisonModel> prices;

  const _ProductPriceData({
    required this.barcode,
    required this.productName,
    required this.prices,
  });
}

class _SavingsOpportunity {
  final String productName;
  final String barcode;
  final String currency;
  final double potentialSavings;
  final String cheapestShop;
  final double cheapestPrice;
  final int shopCount;

  const _SavingsOpportunity({
    required this.productName,
    required this.barcode,
    required this.currency,
    required this.potentialSavings,
    required this.cheapestShop,
    required this.cheapestPrice,
    required this.shopCount,
  });
}
