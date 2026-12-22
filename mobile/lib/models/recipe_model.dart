class RecipeIngredientModel {
  final int id;
  final String name;
  final String? quantity;
  final String? unit;

  const RecipeIngredientModel({
    required this.id,
    required this.name,
    this.quantity,
    this.unit,
  });

  factory RecipeIngredientModel.fromJson(Map<String, dynamic> json) {
    return RecipeIngredientModel(
      id: json['id'] as int,
      name: json['name'] as String,
      quantity: json['quantity'] as String?,
      unit: json['unit'] as String?,
    );
  }
}

class RecipeModel {
  final int id;
  final String name;
  final String? description;
  final String cuisine;
  final String difficulty;
  final int preparationTimeMinutes;
  final int cookingTimeMinutes;
  final int servings;
  final String? imageUrl;
  final String instructions;
  final List<RecipeIngredientModel> ingredients;

  const RecipeModel({
    required this.id,
    required this.name,
    this.description,
    required this.cuisine,
    required this.difficulty,
    required this.preparationTimeMinutes,
    required this.cookingTimeMinutes,
    required this.servings,
    this.imageUrl,
    required this.instructions,
    this.ingredients = const [],
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      cuisine: json['cuisine'] as String,
      difficulty: json['difficulty'] as String,
      preparationTimeMinutes: json['preparation_time_minutes'] as int,
      cookingTimeMinutes: json['cooking_time_minutes'] as int,
      servings: json['servings'] as int,
      imageUrl: json['image_url'] as String?,
      instructions: json['instructions'] as String,
      ingredients:
          (json['ingredients'] as List<dynamic>? ?? [])
              .map(
                (item) => RecipeIngredientModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList(),
    );
  }
}
