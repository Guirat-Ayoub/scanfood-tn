
import 'package:flutter/material.dart';

import '../services/scan_history_service.dart';
import '../services/product_service.dart';
import '../theme/app_colors.dart';
import '../screens/product_details_screen.dart';

class RecentProducts extends StatefulWidget {
  const RecentProducts({super.key});

  @override
  State<RecentProducts> createState() => _RecentProductsState();
}

class _RecentProductsState extends State<RecentProducts> {
  final ScanHistoryService _historyService = ScanHistoryService();
  final ProductService _productService = ProductService();

  late Future<List<Map<String, dynamic>>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = _historyService.getScanHistory();
  }

  void _refreshHistory() {
    setState(() {
      _historyFuture = _historyService.getScanHistory();
    });
  }

  String _formatDate(String? value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value)?.toLocal();

    if (date == null) return '';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month • $hour:$minute';
  }

  Future<void> _openProduct(String barcode) async {
    try {
      final product = await _productService.getProductByBarcode(barcode);

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(product: product),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de charger ce produit.'),
        ),
      );
    }
  }

  Widget _buildProductIcon() {
    return Container(
      color: AppColors.lightGreen,
      child: const Icon(
        Icons.fastfood_rounded,
        color: AppColors.darkGreen,
        size: 29,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 30,
        horizontal: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE9EEE9),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 40,
            color: AppColors.darkGreen,
          ),
          SizedBox(height: 13),
          Text(
            'No products yet',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF26372D),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Scan your first product to see it here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.black45,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE9EEE9),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 35,
            color: Colors.black38,
          ),
          const SizedBox(height: 10),
          const Text(
            'Unable to load recent products',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF26372D),
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _refreshHistory,
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: const Text('Try again'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> item) {
    final imageUrl = item['image_url'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFE9EEE9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(21),
        child: InkWell(
          borderRadius: BorderRadius.circular(21),
          onTap: () => _openProduct(item['barcode'].toString()),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: SizedBox(
                    width: 66,
                    height: 66,
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildProductIcon();
                            },
                          )
                        : _buildProductIcon(),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['product_name'] ?? 'Produit sans nom',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF26372D),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item['brand'] ?? 'Marque inconnue',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: AppColors.darkGreen,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _formatDate(item['scanned_at'] as String?),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.darkGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  width: 29,
                  height: 29,
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _historyFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 120,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.darkGreen,
                strokeWidth: 2,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildErrorState();
        }

        final history = snapshot.data ?? [];

        if (history.isEmpty) {
          return _buildEmptyState();
        }

        final recentProducts = history.take(3).toList();

        return Column(
          children: recentProducts
              .map((item) => _buildProductCard(item))
              .toList(),
        );
      },
    );
  }
}
