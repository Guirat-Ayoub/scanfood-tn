import '../models/fridge_item_model.dart';
import '../models/recipe_model.dart';

class FridgeRecipeRecommendation {
  final RecipeModel recipe;
  final List<String> availableIngredients;
  final List<String> missingIngredients;
  final int matchPercentage;
  final int? nearestExpirationDays;

  const FridgeRecipeRecommendation({
    required this.recipe,
    required this.availableIngredients,
    required this.missingIngredients,
    required this.matchPercentage,
    required this.nearestExpirationDays,
  });
}

class FridgeRecommendationService {
  String _normalizeIngredient(String name) {
    var normalized = name.trim().toLowerCase();

    const aliases = {
      'green peppers': 'green pepper',
      'dried chickpeas': 'chickpeas',
    };

    normalized = aliases[normalized] ?? normalized;

    if (normalized.endsWith('ies')) {
      normalized = '${normalized.substring(0, normalized.length - 3)}y';
    } else if (normalized.endsWith('s') && !normalized.endsWith('ss')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }

    return normalized;
  }

  int? _daysUntilExpiration(DateTime? date) {
    if (date == null) return null;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final expiration = DateTime(date.year, date.month, date.day);

    return expiration.difference(todayDate).inDays;
  }

  List<FridgeRecipeRecommendation> getRecommendations({
    required List<RecipeModel> recipes,
    required List<FridgeItemModel> fridgeItems,
  }) {
    final fridgeIngredients = <String, FridgeItemModel>{};

    for (final item in fridgeItems) {
      final key = _normalizeIngredient(item.name);
      fridgeIngredients.putIfAbsent(key, () => item);
    }

    final recommendations = <FridgeRecipeRecommendation>[];

    for (final recipe in recipes) {
      final requiredIngredients =
          recipe.ingredients
              .where(
                (ingredient) => ingredient.unit?.toLowerCase() != 'optional',
              )
              .toList();

      if (requiredIngredients.isEmpty) continue;

      final available = <String>[];
      final missing = <String>[];
      final expirationDays = <int>[];

      for (final ingredient in requiredIngredients) {
        final key = _normalizeIngredient(ingredient.name);
        final fridgeItem = fridgeIngredients[key];

        if (fridgeItem != null) {
          available.add(ingredient.name);

          final days = _daysUntilExpiration(fridgeItem.expirationDate);

          if (days != null) {
            expirationDays.add(days);
          }
        } else {
          missing.add(ingredient.name);
        }
      }

      final percentage =
          ((available.length / requiredIngredients.length) * 100).round();

      recommendations.add(
        FridgeRecipeRecommendation(
          recipe: recipe,
          availableIngredients: available,
          missingIngredients: missing,
          matchPercentage: percentage,
          nearestExpirationDays:
              expirationDays.isEmpty
                  ? null
                  : expirationDays.reduce((a, b) => a < b ? a : b),
        ),
      );
    }

    recommendations.sort((a, b) {
      final matchComparison = b.matchPercentage.compareTo(a.matchPercentage);

      if (matchComparison != 0) return matchComparison;

      if (a.nearestExpirationDays == null && b.nearestExpirationDays == null) {
        return 0;
      }

      if (a.nearestExpirationDays == null) return 1;
      if (b.nearestExpirationDays == null) return -1;

      return a.nearestExpirationDays!.compareTo(b.nearestExpirationDays!);
    });

    return recommendations;
  }
}
