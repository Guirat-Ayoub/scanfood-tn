import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback? onExpensesPressed;
  final VoidCallback? onBudgetPressed;
  final VoidCallback? onAIPressed;
  final VoidCallback? onRecipesPressed;
  final VoidCallback? onFridgePressed;

  const QuickActions({
    super.key,
    this.onExpensesPressed,
    this.onBudgetPressed,
    this.onAIPressed,
    this.onRecipesPressed,
    this.onFridgePressed,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 11,
      crossAxisSpacing: 11,
      childAspectRatio: 1.35,
      children: [
        _actionCard(
          icon: Icons.restaurant_menu_rounded,
          title: 'Recipes',
          subtitle: 'Discover meal ideas',
          background: const Color(0xFFFFF0DF),
          iconColor: AppColors.orange,
          onTap: onRecipesPressed,
        ),
        _actionCard(
          icon: Icons.kitchen_rounded,
          title: 'My Fridge',
          subtitle: 'Manage your food',
          background: const Color(0xFFE8EFFB),
          iconColor: const Color(0xFF5078B8),
          onTap: onFridgePressed,
        ),
        _actionCard(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Food Expenses',
          subtitle: 'Track your spending',
          background: const Color(0xFFF5EAF5),
          iconColor: const Color(0xFF95639A),
          onTap: onExpensesPressed,
        ),
        _actionCard(
          icon: Icons.savings_rounded,
          title: 'Food Budget',
          subtitle: 'Control your budget',
          background: const Color(0xFFE8F3EC),
          iconColor: const Color(0xFF176B45),
          onTap: onBudgetPressed,
        ),
        _actionCard(
          icon: Icons.auto_awesome_rounded,
          title: 'ScanFood AI',
          subtitle: 'Your food assistant',
          background: const Color(0xFFE7F1E9),
          iconColor: AppColors.darkGreen,
          onTap: onAIPressed,
        ),
      ],
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color background,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFECEFEA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF26372D),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.black45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
