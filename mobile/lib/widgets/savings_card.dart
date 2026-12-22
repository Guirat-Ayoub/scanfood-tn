
import 'package:flutter/material.dart';

import '../models/price_comparison_model.dart';
import '../services/price_comparison_service.dart';
import '../services/scan_history_service.dart';
import '../theme/app_colors.dart';

class SavingsCard extends StatefulWidget {
  final VoidCallback onTap;

  const SavingsCard({
    super.key,
    required this.onTap,
  });

  @override
  State<SavingsCard> createState() => _SavingsCardState();
}

class _SavingsCardState extends State<SavingsCard> {
  final ScanHistoryService _historyService = ScanHistoryService();
  final PriceComparisonService _priceService = PriceComparisonService();

  late Future<Map<String, double>> _savingsFuture;

  @override
  void initState() {
    super.initState();
    _savingsFuture = _loadSavings();
  }

  Future<Map<String, double>> _loadSavings() async {
    final history = await _historyService.getScanHistory();

    final uniqueBarcodes = <String>{};
    final barcodes = <String>[];

    for (final item in history) {
      final barcode = item['barcode']?.toString();

      if (barcode == null || barcode.isEmpty) continue;

      if (uniqueBarcodes.add(barcode)) {
        barcodes.add(barcode);
      }

      if (barcodes.length >= 10) break;
    }

    final totals = <String, double>{};

    for (final barcode in barcodes) {
      try {
        final prices = await _priceService.comparePrices(barcode);

        final groups = <String, List<PriceComparisonModel>>{};

        for (final price in prices) {
          groups.putIfAbsent(price.currency, () => []).add(price);
        }

        for (final entry in groups.entries) {
          if (entry.value.length < 2) continue;

          entry.value.sort((a, b) => a.price.compareTo(b.price));

          final difference =
              entry.value.last.price - entry.value.first.price;

          if (difference > 0) {
            totals.update(
              entry.key,
              (value) => value + difference,
              ifAbsent: () => difference,
            );
          }
        }
      } catch (_) {
        continue;
      }
    }

    return totals;
  }

  String _formatAmount(double amount) => amount.toStringAsFixed(3);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(23),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEAF4EC), Color(0xFFDDEFE2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: AppColors.darkGreen.withValues(alpha: 0.07),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkGreen.withValues(alpha: 0.07),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.savings_rounded,
                  color: AppColors.darkGreen,
                  size: 26,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Savings',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Find better prices and spend smarter.',
                      style: TextStyle(
                        color: Color(0xFF52715E),
                        fontSize: 10,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FutureBuilder<Map<String, double>>(
                future: _savingsFuture,
                builder: (context, snapshot) {
                  String value;
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    value = '...';
                  } else if (snapshot.hasError) {
                    value = 'View';
                  } else {
                    final totals = snapshot.data ?? {};

                    if (totals.isEmpty) {
                      value = 'Explore';
                    } else if (totals.length == 1) {
                      final entry = totals.entries.first;
                      value =
                          '${_formatAmount(entry.value)} ${entry.key}';
                    } else {
                      value = 'Compare';
                    }
                  }

                  return Container(
                    constraints: const BoxConstraints(maxWidth: 115),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: AppColors.darkGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
