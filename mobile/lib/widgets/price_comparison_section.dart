import 'package:flutter/material.dart';

import '../models/price_comparison_model.dart';
import '../services/price_comparison_service.dart';
import '../theme/app_colors.dart';

class PriceComparisonSection extends StatefulWidget {
  final String barcode;

  const PriceComparisonSection({super.key, required this.barcode});

  @override
  State<PriceComparisonSection> createState() => _PriceComparisonSectionState();
}

class _PriceComparisonSectionState extends State<PriceComparisonSection> {
  final PriceComparisonService _service = PriceComparisonService();

  late Future<List<PriceComparisonModel>> _comparisonFuture;

  @override
  void initState() {
    super.initState();
    _loadComparisons();
  }

  void _loadComparisons() {
    _comparisonFuture = _service.comparePrices(widget.barcode);
  }

  void _refresh() {
    setState(_loadComparisons);
  }

  Map<String, List<PriceComparisonModel>> _groupByCurrency(
    List<PriceComparisonModel> comparisons,
  ) {
    final groups = <String, List<PriceComparisonModel>>{};

    for (final comparison in comparisons) {
      groups.putIfAbsent(comparison.currency, () => []).add(comparison);
    }

    for (final prices in groups.values) {
      prices.sort((a, b) => a.price.compareTo(b.price));
    }

    return groups;
  }

  String _formatPrice(double price) => price.toStringAsFixed(3);

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.lightGreen, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.price_check,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Compare prices',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Find the best price in nearby shops',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _refresh,
                tooltip: 'Refresh prices',
                icon: const Icon(Icons.refresh, color: AppColors.darkGreen),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FutureBuilder<List<PriceComparisonModel>>(
            future: _comparisonFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.darkGreen,
                    ),
                  ),
                );
              }

              if (snapshot.hasError) {
                return _buildMessage(
                  icon: Icons.cloud_off_outlined,
                  message: 'Unable to load price comparisons.',
                  action: TextButton(
                    onPressed: _refresh,
                    child: const Text('Try again'),
                  ),
                );
              }

              final comparisons = snapshot.data ?? [];

              if (comparisons.isEmpty) {
                return _buildMessage(
                  icon: Icons.storefront_outlined,
                  message: 'No shop prices available for this product yet.',
                );
              }

              final groups = _groupByCurrency(comparisons);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...groups.entries.map(
                    (entry) => _buildCurrencyGroup(
                      currency: entry.key,
                      prices: entry.value,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.grey),
                      SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Savings shown are potential savings based on '
                          'the recorded shop prices. Prices may change.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyGroup({
    required String currency,
    required List<PriceComparisonModel> prices,
  }) {
    final cheapest = prices.first;
    final mostExpensive = prices.last;
    final potentialSavings = mostExpensive.price - cheapest.price;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (prices.length > 1)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.savings_outlined,
                    color: AppColors.darkGreen,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Potential savings',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          '${_formatPrice(potentialSavings)} $currency',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Text(
            '${prices.length} shop${prices.length == 1 ? '' : 's'} · $currency',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          ...prices.map((comparison) {
            final isCheapest = comparison.shopId == cheapest.shopId;

            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    isCheapest
                        ? AppColors.lightGreen.withValues(alpha: 0.55)
                        : AppColors.cream,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color:
                      isCheapest
                          ? AppColors.darkGreen.withValues(alpha: 0.25)
                          : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isCheapest
                        ? Icons.emoji_events_outlined
                        : Icons.storefront_outlined,
                    color:
                        isCheapest ? AppColors.darkGreen : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          comparison.shopName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        if (comparison.city != null &&
                            comparison.city!.isNotEmpty)
                          Text(
                            comparison.city!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        Text(
                          'Updated: ${_formatDate(comparison.recordedAt)}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${_formatPrice(comparison.price)} $currency',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color:
                              isCheapest ? AppColors.darkGreen : Colors.black87,
                        ),
                      ),
                      if (isCheapest)
                        const Text(
                          'Best price',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String message,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.grey),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            if (action != null) action,
          ],
        ),
      ),
    );
  }
}
