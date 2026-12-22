import 'package:flutter/material.dart';

import '../models/recipe_model.dart';
import '../theme/app_colors.dart';

class RecipeDetailsScreen extends StatelessWidget {
  final RecipeModel recipe;

  const RecipeDetailsScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.darkGreen,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                recipe.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                ),
              ),
              background: _buildRecipeImage(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (recipe.description != null) ...[
                    Text(
                      recipe.description!,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  _buildInformationCard(),
                  const SizedBox(height: 26),
                  _buildSectionTitle('Ingrédients'),
                  const SizedBox(height: 12),
                  _buildIngredientsList(),
                  const SizedBox(height: 26),
                  _buildSectionTitle('Préparation'),
                  const SizedBox(height: 12),
                  _buildInstructions(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeImage() {
    if (recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty) {
      return Image.network(
        recipe.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildImagePlaceholder();
        },
      );
    }

    return _buildImagePlaceholder();
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.lightGreen,
      child: const Center(
        child: Icon(
          Icons.restaurant_menu,
          size: 90,
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  Widget _buildInformationCard() {
    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildInformationItem(
                    Icons.restaurant,
                    'Cuisine',
                    recipe.cuisine,
                  ),
                ),
                Expanded(
                  child: _buildInformationItem(
                    Icons.signal_cellular_alt,
                    'Difficulté',
                    recipe.difficulty,
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: _buildInformationItem(
                    Icons.timer_outlined,
                    'Préparation',
                    '${recipe.preparationTimeMinutes} min',
                  ),
                ),
                Expanded(
                  child: _buildInformationItem(
                    Icons.local_fire_department_outlined,
                    'Cuisson',
                    '${recipe.cookingTimeMinutes} min',
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            _buildInformationItem(
              Icons.people_outline,
              'Portions',
              '${recipe.servings} personnes',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformationItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.orange, size: 23),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: AppColors.darkGreen,
      ),
    );
  }

  Widget _buildIngredientsList() {
    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children:
              recipe.ingredients.map((ingredient) {
                final quantity = [
                  ingredient.quantity,
                  ingredient.unit,
                ].where((value) => value != null && value.isNotEmpty).join(' ');

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.circle,
                        size: 9,
                        color: AppColors.orange,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          ingredient.name,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      if (quantity.isNotEmpty)
                        Text(
                          quantity,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    final steps =
        recipe.instructions
            .split('\n')
            .map((step) => step.trim())
            .where((step) => step.isNotEmpty)
            .toList();

    return Column(
      children: List.generate(steps.length, (index) {
        return Card(
          color: Colors.white,
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.lightGreen,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    steps[index],
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
