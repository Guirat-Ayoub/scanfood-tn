import 'package:flutter/material.dart';

import '../services/scan_history_service.dart';
import '../services/favorite_service.dart';
import '../theme/app_colors.dart';

class DashboardStats extends StatefulWidget {
  const DashboardStats({super.key});

  @override
  State<DashboardStats> createState() => _DashboardStatsState();
}

class _DashboardStatsState extends State<DashboardStats> {
  final ScanHistoryService _historyService = ScanHistoryService();
  final FavoriteService _favoriteService = FavoriteService();

  late Future<List<int>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = _loadStats();
  }

  Future<List<int>> _loadStats() async {
    final results = await Future.wait([
      _historyService.getScanHistory(),
      _favoriteService.getFavorites(),
    ]);

    final history = results[0] as List<Map<String, dynamic>>;
    final favorites = results[1] as List;

    return [history.length, favorites.length];
  }

  void _refreshStats() {
    setState(() {
      _statsFuture = _loadStats();
    });
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required int value,
    required Color iconColor,
    required Color iconBackground,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE9EEE9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, size: 21, color: iconColor),
                ),
                Icon(
                  Icons.trending_up_rounded,
                  size: 17,
                  color: AppColors.darkGreen.withValues(alpha: 0.35),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.2,
                color: AppColors.darkGreen,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF34463A),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.black45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<int>>(
      future: _statsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 150,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.darkGreen,
                strokeWidth: 2,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: TextButton.icon(
              onPressed: _refreshStats,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh statistics'),
            ),
          );
        }

        final totalScans = snapshot.data![0];
        final totalFavorites = snapshot.data![1];

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatCard(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Total scans',
              subtitle: 'Products explored',
              value: totalScans,
              iconColor: AppColors.darkGreen,
              iconBackground: AppColors.lightGreen,
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              icon: Icons.favorite_rounded,
              title: 'My favorites',
              subtitle: 'Saved products',
              value: totalFavorites,
              iconColor: Colors.redAccent,
              iconBackground: const Color(0xFFFFE9E9),
            ),
          ],
        );
      },
    );
  }
}
