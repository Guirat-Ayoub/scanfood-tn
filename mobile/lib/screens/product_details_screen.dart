import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../theme/app_colors.dart';
import '../widgets/favorite_button.dart';
import '../widgets/price_comparison_section.dart';
import 'add_expense_screen.dart';

class ProductDetailsScreen extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  bool get _usesMillilitres {
    final basis = (product.nutritionDataPer ?? '').toLowerCase().replaceAll(
      ' ',
      '',
    );

    return basis == '100ml';
  }

  String get _nutritionBasis => _usesMillilitres ? '100 ml' : '100 g';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text(
          'Fiche produit',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.darkGreen,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductHeader(),
            const SizedBox(height: 16),
            _buildRecordPurchaseButton(context),
            const SizedBox(height: 20),
            PriceComparisonSection(barcode: product.barcode),
            _buildNutritionScoreCard(),
            const SizedBox(height: 24),
            _buildSectionTitle('Informations générales'),
            _buildInfoCard([
              _buildInfoRow('Code-barres', product.barcode),
              _buildInfoRow('Marque', product.brands),
              _buildInfoRow('Quantité', product.quantity),
              _buildInfoRow(
                'Nutri-Score',
                product.nutriscoreGrade?.toUpperCase(),
              ),
            ]),
            const SizedBox(height: 24),
            _buildSectionTitle('Valeurs nutritionnelles'),
            _buildNutritionGrid(),
            const SizedBox(height: 8),
            Text(
              'Valeurs nutritionnelles pour $_nutritionBasis, selon les données déclarées.',
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Allergènes'),
            _buildAllergensCard(),
            const SizedBox(height: 24),
            _buildSectionTitle('Ingrédients'),
            _buildIngredientsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordPurchaseButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => AddExpenseScreen(product: product),
            ),
          );
        },
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text(
          'Enregistrer cet achat',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _buildAllergensCard() {
    if (product.allergens.isEmpty) {
      return _buildInfoCard([
        const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.grey, size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Informations sur les allergènes non disponibles.',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'L’absence d’allergènes enregistrés ne garantit pas que le produit n’en contient aucun. Vérifiez toujours l’emballage.',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ]);
    }

    final allergenNames =
        product.allergens.map(_translateAllergen).toSet().toList();

    return _buildInfoCard([
      const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.deepOrange, size: 22),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Allergènes signalés dans le produit',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children:
            allergenNames.map((name) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE8DC),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.deepOrange.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 15,
                      color: Colors.deepOrange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      name,
                      style: const TextStyle(
                        color: Color(0xFF9B3515),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
      const SizedBox(height: 14),
      const Text(
        'Vérifiez toujours la liste des ingrédients et les mentions de traces éventuelles sur l’emballage.',
        style: TextStyle(fontSize: 12, color: Colors.black54),
      ),
    ]);
  }

  String _translateAllergen(String tag) {
    const translations = {
      'en:milk': 'Lait',
      'en:nuts': 'Fruits à coque',
      'en:peanuts': 'Arachides',
      'en:soybeans': 'Soja',
      'en:eggs': 'Œufs',
      'en:gluten': 'Gluten',
      'en:wheat': 'Blé',
      'en:fish': 'Poisson',
      'en:crustaceans': 'Crustacés',
      'en:celery': 'Céleri',
      'en:mustard': 'Moutarde',
      'en:sesame-seeds': 'Graines de sésame',
      'en:lupin': 'Lupin',
      'en:molluscs': 'Mollusques',
      'en:sulphur-dioxide-and-sulphites': 'Sulfites',
      'en:almonds': 'Amandes',
      'en:hazelnuts': 'Noisettes',
      'en:walnuts': 'Noix',
      'en:cashews': 'Noix de cajou',
      'en:pistachios': 'Pistaches',
      'en:pecans': 'Noix de pécan',
      'en:brazil-nuts': 'Noix du Brésil',
      'en:macadamia-nuts': 'Noix de macadamia',
      'en:barley': 'Orge',
      'en:rye': 'Seigle',
      'en:oats': 'Avoine',
    };

    if (translations.containsKey(tag)) {
      return translations[tag]!;
    }

    final readableTag =
        tag.replaceFirst(RegExp(r'^[a-z]{2}:'), '').replaceAll('-', ' ').trim();

    if (readableTag.isEmpty) {
      return 'Allergène inconnu';
    }

    return readableTag[0].toUpperCase() + readableTag.substring(1);
  }

  Widget _buildIngredientsCard() {
    final ingredients = product.ingredientsText?.trim() ?? '';

    if (ingredients.isEmpty) {
      return _buildInfoCard([
        const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.grey, size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Liste des ingrédients non disponible.',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      ]);
    }

    final allergenNames =
        product.allergens.map(_translateAllergen).toSet().toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.restaurant_menu, color: AppColors.darkGreen, size: 21),
              SizedBox(width: 9),
              Text(
                'Composition du produit',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.7,
                  color: Colors.black87,
                ),
                children: _buildIngredientSpans(ingredients),
              ),
            ),
          ),
          if (allergenNames.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text(
              'Allergènes signalés',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  allergenNames.map((name) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE8DC),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: Color(0xFF9B3515),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Les informations proviennent de la base de données. Vérifiez toujours l’emballage, notamment les mentions de traces.',
            style: TextStyle(fontSize: 11, color: Colors.black54, height: 1.5),
          ),
        ],
      ),
    );
  }

  List<TextSpan> _buildIngredientSpans(String ingredients) {
    final terms = <String>[];

    for (final allergen in product.allergens) {
      switch (allergen) {
        case 'en:milk':
          terms.addAll(['milk', 'lait', 'whey', 'casein']);
        case 'en:nuts':
          terms.addAll([
            'nuts',
            'hazelnut',
            'hazelnuts',
            'almond',
            'almonds',
            'noisette',
            'noisettes',
            'amande',
            'amandes',
            'walnut',
            'walnuts',
            'cashew',
            'cashews',
            'pistachio',
            'pistachios',
          ]);
        case 'en:peanuts':
          terms.addAll(['peanut', 'peanuts', 'arachide', 'arachides']);
        case 'en:soybeans':
          terms.addAll(['soy', 'soya', 'soybeans', 'soja']);
        case 'en:eggs':
          terms.addAll(['egg', 'eggs', 'œuf', 'œufs', 'oeuf', 'oeufs']);
        case 'en:wheat':
          terms.addAll(['wheat', 'blé', 'ble']);
        case 'en:gluten':
          terms.addAll(['gluten']);
        case 'en:fish':
          terms.addAll(['fish', 'poisson']);
        case 'en:sesame-seeds':
          terms.addAll(['sesame', 'sésame']);
        case 'en:mustard':
          terms.addAll(['mustard', 'moutarde']);
        case 'en:celery':
          terms.addAll(['celery', 'céleri']);
      }
    }

    if (terms.isEmpty) {
      return [TextSpan(text: ingredients)];
    }

    terms.sort((a, b) => b.length.compareTo(a.length));

    final pattern = RegExp(
      '\\b(?:${terms.map(RegExp.escape).join('|')})\\b',
      caseSensitive: false,
    );

    final spans = <TextSpan>[];
    var currentIndex = 0;

    for (final match in pattern.allMatches(ingredients)) {
      if (match.start > currentIndex) {
        spans.add(
          TextSpan(text: ingredients.substring(currentIndex, match.start)),
        );
      }

      spans.add(
        TextSpan(
          text: match.group(0),
          style: const TextStyle(
            color: Color(0xFFB54720),
            fontWeight: FontWeight.bold,
            backgroundColor: Color(0xFFFFE8DC),
          ),
        ),
      );

      currentIndex = match.end;
    }

    if (currentIndex < ingredients.length) {
      spans.add(TextSpan(text: ingredients.substring(currentIndex)));
    }

    return spans;
  }

  String _translateNutritionExplanation(String explanation) {
    const translations = {
      'A reliable beverage score requires nutritional data declared per 100 ml':
          'Pour calculer un score fiable pour cette boisson, les données nutritionnelles doivent être déclarées pour 100 ml.',
      'A reliable food score requires nutritional data per 100 g':
          'Pour calculer un score fiable pour cet aliment, les données nutritionnelles doivent être déclarées pour 100 g.',
      'Insufficient or invalid essential nutritional data to calculate a reliable score':
          'Les données nutritionnelles essentielles sont manquantes ou invalides.',
      'Some optional nutritional information is missing':
          'Certaines informations nutritionnelles complémentaires sont manquantes.',
      'Some optional nutritional values are invalid':
          'Certaines valeurs nutritionnelles complémentaires sont invalides.',
      'Very high sugar content': 'Teneur très élevée en sucres.',
      'High sugar content': 'Teneur élevée en sucres.',
      'Moderate sugar content': 'Teneur modérée en sucres.',
      'Very high saturated fat content':
          'Teneur très élevée en graisses saturées.',
      'High saturated fat content': 'Teneur élevée en graisses saturées.',
      'Elevated saturated fat content': 'Teneur notable en graisses saturées.',
      'Very high salt content': 'Teneur très élevée en sel.',
      'High salt content': 'Teneur élevée en sel.',
      'Elevated salt content': 'Teneur notable en sel.',
      'Very high energy density': 'Densité énergétique très élevée.',
      'High energy density': 'Densité énergétique élevée.',
      'Good fiber content': 'Bonne teneur en fibres.',
      'Good protein content': 'Bonne teneur en protéines.',
    };

    return translations[explanation] ?? explanation;
  }

  Widget _buildNutritionExplanations() {
    if (product.nutritionExplanations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          product.nutritionExplanations.map((explanation) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 17,
                    color: AppColors.darkGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _translateNutritionExplanation(explanation),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _buildNutritionScoreCard() {
    final score = product.nutritionScore;
    final isReliable = product.nutritionIsReliable;
    final progress = score == null ? 0.0 : (score / 10).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Score nutritionnel ScanFood',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 20),
          if (score == null) ...[
            const Center(
              child: Column(
                children: [
                  Icon(Icons.info_outline, size: 40, color: Colors.orange),
                  SizedBox(height: 10),
                  Text(
                    'Score indisponible',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Nous préférons ne pas afficher de score plutôt que de présenter une estimation peu fiable.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildNutritionExplanations(),
          ] else ...[
            Center(
              child: Column(
                children: [
                  Text(
                    '${score.toStringAsFixed(1)} / 10',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: AppColors.lightGreen,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  isReliable ? Icons.check_circle : Icons.warning_amber,
                  color: isReliable ? AppColors.darkGreen : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isReliable
                        ? 'Données suffisantes pour le calcul'
                        : 'Fiabilité limitée des données',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            if (product.nutritionExplanations.isNotEmpty) ...[
              const SizedBox(height: 14),
              _buildNutritionExplanations(),
            ],
            if (product.nutritionPenalties.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Points de vigilance',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...product.nutritionPenalties.entries.map(
                (entry) => _buildScoreDetail(entry.key, entry.value, false),
              ),
            ],
            if (product.nutritionBonuses.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Points positifs',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...product.nutritionBonuses.entries.map(
                (entry) => _buildScoreDetail(entry.key, entry.value, true),
              ),
            ],
          ],
          const SizedBox(height: 16),
          const Divider(),
          const Text(
            'Ce score est expérimental et ne constitue pas un avis médical ni un Nutri-Score officiel.',
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreDetail(String nutrient, double points, bool isBonus) {
    const labels = {
      'energy': 'Énergie',
      'sugars': 'Sucres',
      'salt': 'Sel',
      'saturated_fat': 'Graisses saturées',
      'fiber': 'Fibres',
      'protein': 'Protéines',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            isBonus ? Icons.add_circle : Icons.remove_circle,
            color: isBonus ? AppColors.darkGreen : Colors.orange,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(labels[nutrient] ?? nutrient)),
          Text(
            '${isBonus ? '+' : '-'}${points.toStringAsFixed(1)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isBonus ? AppColors.darkGreen : Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionGrid() {
    final values =
        _usesMillilitres
            ? [
              product.energyKcal100ml,
              product.fat100ml,
              product.saturatedFat100ml,
              product.carbohydrates100ml,
              product.sugars100ml,
              product.fiber100ml,
              product.proteins100ml,
              product.salt100ml,
            ]
            : [
              product.energyKcal100g,
              product.fat100g,
              product.saturatedFat100g,
              product.carbohydrates100g,
              product.sugars100g,
              product.fiber100g,
              product.proteins100g,
              product.salt100g,
            ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.65,
      children: [
        _buildNutrientCard(
          'Énergie',
          values[0],
          'kcal',
          Icons.local_fire_department,
        ),
        _buildNutrientCard(
          'Matières grasses',
          values[1],
          'g',
          Icons.water_drop,
        ),
        _buildNutrientCard('Graisses saturées', values[2], 'g', Icons.opacity),
        _buildNutrientCard('Glucides', values[3], 'g', Icons.grain),
        _buildNutrientCard('Sucres', values[4], 'g', Icons.cake),
        _buildNutrientCard('Fibres', values[5], 'g', Icons.eco),
        _buildNutrientCard('Protéines', values[6], 'g', Icons.fitness_center),
        _buildNutrientCard('Sel', values[7], 'g', Icons.restaurant),
      ],
    );
  }

  Widget _buildNutrientCard(
    String label,
    double? value,
    String unit,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.darkGreen, size: 19),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
            ],
          ),
          Text(
            value == null ? 'N/D' : '${value.toStringAsFixed(1)} $unit',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          Text(
            'pour $_nutritionBasis',
            style: const TextStyle(fontSize: 10, color: Colors.black45),
          ),
        ],
      ),
    );
  }

  Widget _buildProductHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          if (product.imageUrl != null && product.imageUrl!.isNotEmpty)
            Image.network(
              product.imageUrl!,
              height: 150,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.fastfood,
                  size: 100,
                  color: AppColors.darkGreen,
                );
              },
            )
          else
            const Icon(Icons.fastfood, size: 100, color: AppColors.darkGreen),
          const SizedBox(height: 16),
          Text(
            product.productName ?? 'Produit sans nom',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          if (product.brands != null) ...[
            const SizedBox(height: 6),
            Text(
              product.brands!,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            FavoriteButton(product: product),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(String label, dynamic value, [String unit = '']) {
    final displayValue =
        value == null ? 'Non disponible' : '$value $unit'.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
