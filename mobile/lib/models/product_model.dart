class ProductModel {
  final String barcode;
  final String? productName;
  final String? brands;
  final String? quantity;
  final String? imageUrl;
  final String? ingredientsText;
  final String? nutriscoreGrade;
  final String? nutritionDataPer;

  final List<String> categories;
  final List<String> allergens;

  final double? energyKcal100g;
  final double? fat100g;
  final double? saturatedFat100g;
  final double? carbohydrates100g;
  final double? sugars100g;
  final double? fiber100g;
  final double? proteins100g;
  final double? salt100g;

  final double? energyKcal100ml;
  final double? fat100ml;
  final double? saturatedFat100ml;
  final double? carbohydrates100ml;
  final double? sugars100ml;
  final double? fiber100ml;
  final double? proteins100ml;
  final double? salt100ml;

  final double? nutritionScore;
  final Map<String, double> nutritionPenalties;
  final Map<String, double> nutritionBonuses;
  final List<String> nutritionExplanations;
  final List<String> nutritionMissingData;
  final bool nutritionIsReliable;

  const ProductModel({
    required this.barcode,
    this.productName,
    this.brands,
    this.quantity,
    this.imageUrl,
    this.ingredientsText,
    this.nutriscoreGrade,
    this.nutritionDataPer,
    this.categories = const [],
    this.allergens = const [],
    this.energyKcal100g,
    this.fat100g,
    this.saturatedFat100g,
    this.carbohydrates100g,
    this.sugars100g,
    this.fiber100g,
    this.proteins100g,
    this.salt100g,
    this.energyKcal100ml,
    this.fat100ml,
    this.saturatedFat100ml,
    this.carbohydrates100ml,
    this.sugars100ml,
    this.fiber100ml,
    this.proteins100ml,
    this.salt100ml,
    this.nutritionScore,
    this.nutritionPenalties = const {},
    this.nutritionBonuses = const {},
    this.nutritionExplanations = const [],
    this.nutritionMissingData = const [],
    this.nutritionIsReliable = false,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      barcode: json['barcode'] as String,
      productName: json['product_name'] as String?,
      brands: json['brands'] as String?,
      quantity: json['quantity'] as String?,
      imageUrl: json['image_url'] as String?,
      ingredientsText: json['ingredients_text'] as String?,
      nutriscoreGrade: json['nutriscore_grade'] as String?,
      nutritionDataPer: json['nutrition_data_per'] as String?,
      categories:
          (json['categories'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      allergens:
          (json['allergens'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),

      energyKcal100g: (json['energy_kcal_100g'] as num?)?.toDouble(),
      fat100g: (json['fat_100g'] as num?)?.toDouble(),
      saturatedFat100g: (json['saturated_fat_100g'] as num?)?.toDouble(),
      carbohydrates100g: (json['carbohydrates_100g'] as num?)?.toDouble(),
      sugars100g: (json['sugars_100g'] as num?)?.toDouble(),
      fiber100g: (json['fiber_100g'] as num?)?.toDouble(),
      proteins100g: (json['proteins_100g'] as num?)?.toDouble(),
      salt100g: (json['salt_100g'] as num?)?.toDouble(),

      energyKcal100ml: (json['energy_kcal_100ml'] as num?)?.toDouble(),
      fat100ml: (json['fat_100ml'] as num?)?.toDouble(),
      saturatedFat100ml: (json['saturated_fat_100ml'] as num?)?.toDouble(),
      carbohydrates100ml: (json['carbohydrates_100ml'] as num?)?.toDouble(),
      sugars100ml: (json['sugars_100ml'] as num?)?.toDouble(),
      fiber100ml: (json['fiber_100ml'] as num?)?.toDouble(),
      proteins100ml: (json['proteins_100ml'] as num?)?.toDouble(),
      salt100ml: (json['salt_100ml'] as num?)?.toDouble(),

      nutritionScore: (json['nutrition_score'] as num?)?.toDouble(),
      nutritionPenalties:
          (json['nutrition_penalties'] as Map<String, dynamic>? ?? {}).map(
            (key, value) => MapEntry(key, (value as num).toDouble()),
          ),
      nutritionBonuses: (json['nutrition_bonuses'] as Map<String, dynamic>? ??
              {})
          .map((key, value) => MapEntry(key, (value as num).toDouble())),
      nutritionExplanations:
          (json['nutrition_explanations'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      nutritionMissingData:
          (json['nutrition_missing_data'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      nutritionIsReliable: json['nutrition_is_reliable'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'barcode': barcode,
      'product_name': productName,
      'brands': brands,
      'quantity': quantity,
      'image_url': imageUrl,
      'ingredients_text': ingredientsText,
      'nutriscore_grade': nutriscoreGrade,
      'nutrition_data_per': nutritionDataPer,
      'categories': categories,
      'allergens': allergens,

      'energy_kcal_100g': energyKcal100g,
      'fat_100g': fat100g,
      'saturated_fat_100g': saturatedFat100g,
      'carbohydrates_100g': carbohydrates100g,
      'sugars_100g': sugars100g,
      'fiber_100g': fiber100g,
      'proteins_100g': proteins100g,
      'salt_100g': salt100g,

      'energy_kcal_100ml': energyKcal100ml,
      'fat_100ml': fat100ml,
      'saturated_fat_100ml': saturatedFat100ml,
      'carbohydrates_100ml': carbohydrates100ml,
      'sugars_100ml': sugars100ml,
      'fiber_100ml': fiber100ml,
      'proteins_100ml': proteins100ml,
      'salt_100ml': salt100ml,

      'nutrition_score': nutritionScore,
      'nutrition_penalties': nutritionPenalties,
      'nutrition_bonuses': nutritionBonuses,
      'nutrition_explanations': nutritionExplanations,
      'nutrition_missing_data': nutritionMissingData,
      'nutrition_is_reliable': nutritionIsReliable,
    };
  }
}
