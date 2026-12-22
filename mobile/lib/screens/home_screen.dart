import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/home_greeting.dart';
import '../widgets/home_header.dart';
import '../widgets/quick_actions.dart';
import '../widgets/recent_products.dart';
import '../widgets/savings_card.dart';
import '../widgets/scan_card.dart';
import '../widgets/section_title.dart';
import '../widgets/dashboard_stats.dart';
import 'scanner_screen.dart';
import 'recipes_screen.dart';
import 'favorites_screen.dart';
import 'scan_history_screen.dart';
import 'profile_screen.dart';
import 'fridge_screen.dart';
import 'expenses_screen.dart';
import 'budget_screen.dart';
import 'ai_chat_screen.dart';
import 'savings_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  int _homeRefreshKey = 0;

  void _navigateToTab(int index) {
    setState(() {
      selectedIndex = index;

      if (index == 0) {
        _homeRefreshKey++;
      }
    });
  }

  void _openExpenses() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ExpensesScreen()),
    );
  }

  void _openSavings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SavingsScreen()),
    );
  }

  void _openBudget() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BudgetScreen()),
    );
  }

  void _openAI() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AIChatScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHome(),
      ScannerScreen(isActive: selectedIndex == 1),
      const RecipesScreen(),
      const FridgeScreen(),
      const FavoritesScreen(),
      const ScanHistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 72,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.lightGreen,
          elevation: 8,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              fontSize: 11,
              fontWeight:
                  states.contains(WidgetState.selected)
                      ? FontWeight.w800
                      : FontWeight.w500,
              color:
                  states.contains(WidgetState.selected)
                      ? AppColors.darkGreen
                      : Colors.black54,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            return IconThemeData(
              size: 23,
              color:
                  states.contains(WidgetState.selected)
                      ? AppColors.darkGreen
                      : Colors.black45,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: _navigateToTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.qr_code_scanner),
              selectedIcon: Icon(Icons.qr_code_scanner),
              label: 'Scanner',
            ),
            NavigationDestination(
              icon: Icon(Icons.restaurant_menu_outlined),
              selectedIcon: Icon(Icons.restaurant_menu),
              label: 'Recipes',
            ),
            NavigationDestination(
              icon: Icon(Icons.kitchen_outlined),
              selectedIcon: Icon(Icons.kitchen),
              label: 'Fridge',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_outline),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favorites',
            ),
            NavigationDestination(
              icon: Icon(Icons.history),
              selectedIcon: Icon(Icons.history),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHome() {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HomeHeader(),
            const SizedBox(height: 27),
            const HomeGreeting(),
            const SizedBox(height: 23),
            ScanCard(onScanPressed: () => _navigateToTab(1)),
            const SizedBox(height: 32),
            SectionTitle(
              title: 'Explore ScanFood',
              action: 'Favorites',
              onAction: () => _navigateToTab(4),
            ),
            const SizedBox(height: 16),
            QuickActions(
              onExpensesPressed: _openExpenses,
              onBudgetPressed: _openBudget,
              onAIPressed: _openAI,
              onRecipesPressed: () => _navigateToTab(2),
              onFridgePressed: () => _navigateToTab(3),
            ),
            const SizedBox(height: 32),
            const SectionTitle(title: 'Your activity', action: ''),
            const SizedBox(height: 16),
            DashboardStats(key: ValueKey('stats_$_homeRefreshKey')),
            const SizedBox(height: 23),
            SavingsCard(
              key: ValueKey('savings_$_homeRefreshKey'),
              onTap: _openSavings,
            ),
            const SizedBox(height: 32),
            SectionTitle(
              title: 'Recently scanned',
              action: 'View all',
              onAction: () => _navigateToTab(5),
            ),
            const SizedBox(height: 16),
            RecentProducts(key: ValueKey('recent_$_homeRefreshKey')),
          ],
        ),
      ),
    );
  }
}
