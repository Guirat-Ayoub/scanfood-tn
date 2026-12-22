import 'package:flutter/material.dart';
import '../models/fridge_item_model.dart';
import '../models/recipe_model.dart';
import '../services/fridge_service.dart';
import '../services/recipe_service.dart';
import '../services/fridge_recommendation_service.dart';
import '../screens/recipe_details_screen.dart';
import '../theme/app_colors.dart';

class FridgeScreen extends StatefulWidget {
  const FridgeScreen({super.key});

  @override
  State<FridgeScreen> createState() => _FridgeScreenState();
}

class _FridgeScreenState extends State<FridgeScreen> {
  final FridgeService _fridgeService = FridgeService();
  final RecipeService _recipeService = RecipeService();
  final FridgeRecommendationService _recommendationService =
      FridgeRecommendationService();

  List<FridgeItemModel> _items = [];
  List<FridgeRecipeRecommendation> _recommendations = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _fridgeService.getFridgeItems(),
        _recipeService.getAllRecipes(),
      ]);

      final items = results[0] as List<FridgeItemModel>;
      final recipes = results[1] as List<RecipeModel>;

      if (!mounted) return;

      items.sort((a, b) {
        final dateA = _daysUntilExpiration(a.expirationDate);
        final dateB = _daysUntilExpiration(b.expirationDate);

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateA.compareTo(dateB);
      });

      final recommendations = _recommendationService.getRecommendations(
        recipes: recipes,
        fridgeItems: items,
      );

      setState(() {
        _items = items;
        _recommendations = recommendations;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  int? _daysUntilExpiration(DateTime? date) {
    if (date == null) return null;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final expiration = DateTime(date.year, date.month, date.day);

    return expiration.difference(todayDate).inDays;
  }

  int get _expiredCount {
    return _items.where((item) {
      final difference = _daysUntilExpiration(item.expirationDate);
      return difference != null && difference < 0;
    }).length;
  }

  int get _expiringSoonCount {
    return _items.where((item) {
      final difference = _daysUntilExpiration(item.expirationDate);
      return difference != null && difference >= 0 && difference <= 3;
    }).length;
  }

  String _formatExpirationDate(DateTime? date) {
    if (date == null) return 'Date non renseignée';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _expirationLabel(DateTime? date) {
    if (date == null) return 'Sans date limite';

    final difference = _daysUntilExpiration(date)!;

    if (difference < 0) return 'Expiré';
    if (difference == 0) return 'Expire aujourd’hui';
    if (difference == 1) return 'Expire demain';
    if (difference <= 3) return 'Expire dans $difference jours';

    return 'Date limite : ${_formatExpirationDate(date)}';
  }

  Color _expirationColor(DateTime? date) {
    if (date == null) return Colors.grey;

    final difference = _daysUntilExpiration(date)!;

    if (difference < 0) return Colors.red;
    if (difference <= 3) return AppColors.orange;

    return AppColors.darkGreen;
  }

  void _openRecipeDetails(RecipeModel recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailsScreen(recipe: recipe),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.darkGreen, Color(0xFF23734D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.kitchen_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mon réfrigérateur',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Gardez le contrôle de vos aliments',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _loadItems,
                tooltip: 'Actualiser',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _buildHeaderStat(
                  icon: Icons.inventory_2_outlined,
                  value: _items.length.toString(),
                  label: 'Aliments',
                ),
              ),
              Container(
                width: 1,
                height: 38,
                color: Colors.white.withValues(alpha: 0.25),
              ),
              Expanded(
                child: _buildHeaderStat(
                  icon: Icons.warning_amber_rounded,
                  value: _expiredCount.toString(),
                  label: 'Expirés',
                ),
              ),
              Container(
                width: 1,
                height: 38,
                color: Colors.white.withValues(alpha: 0.25),
              ),
              Expanded(
                child: _buildHeaderStat(
                  icon: Icons.schedule_rounded,
                  value: _expiringSoonCount.toString(),
                  label: 'Bientôt',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 19),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildExpirationSummary() {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            title: 'Produits expirés',
            subtitle: 'À vérifier',
            count: _expiredCount,
            icon: Icons.error_outline_rounded,
            color: Colors.red,
            backgroundColor: const Color(0xFFFFF0EF),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            title: 'À consommer bientôt',
            subtitle: 'Dans les 3 jours',
            count: _expiringSoonCount,
            icon: Icons.schedule_rounded,
            color: AppColors.orange,
            backgroundColor: const Color(0xFFFFF5E9),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String subtitle,
    required int count,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 21),
              const Spacer(),
              Text(
                count.toString(),
                style: TextStyle(
                  color: color,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF303830),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading({
    required String title,
    required String subtitle,
    IconData? icon,
  }) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: AppColors.darkGreen, size: 19),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24352A),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(FridgeRecipeRecommendation recommendation) {
    final recipe = recommendation.recipe;
    final percentage = recommendation.matchPercentage;

    final matchColor =
        percentage >= 75
            ? AppColors.darkGreen
            : percentage >= 40
            ? AppColors.orange
            : Colors.grey;

    final expirationDays = recommendation.nearestExpirationDays;

    String expirationMessage() {
      if (expirationDays == null) {
        return 'Aucune date d’expiration connue';
      }
      if (expirationDays < 0) {
        return 'Utilise un ingrédient déjà expiré';
      }
      if (expirationDays == 0) {
        return 'Utilise un ingrédient qui expire aujourd’hui';
      }
      if (expirationDays == 1) {
        return 'Utilise un ingrédient qui expire demain';
      }
      return 'Utilise un ingrédient qui expire dans $expirationDays jours';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EDE8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openRecipeDetails(recipe),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      recipe.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF26372C),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: matchColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$percentage%',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: matchColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (percentage / 100).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: Colors.grey.shade200,
                  color: matchColor,
                ),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.darkGreen,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      '${recommendation.availableIngredients.length} ingrédients disponibles',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.remove_circle_outline_rounded,
                    size: 16,
                    color: AppColors.orange,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${recommendation.missingIngredients.length} manquants',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
              if (expirationDays != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 16,
                        color: AppColors.orange,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          expirationMessage(),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (recommendation.availableIngredients.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text(
                  'Disponibles',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: Color(0xFF536357),
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children:
                      recommendation.availableIngredients
                          .map(
                            (name) => _buildIngredientChip(
                              name,
                              AppColors.lightGreen,
                              AppColors.darkGreen,
                            ),
                          )
                          .toList(),
                ),
              ],
              if (recommendation.missingIngredients.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Manquants',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: Color(0xFF536357),
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children:
                      recommendation.missingIngredients
                          .map(
                            (name) => _buildIngredientChip(
                              name,
                              const Color(0xFFFFF0E8),
                              Colors.deepOrange,
                            ),
                          )
                          .toList(),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Voir la recette',
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.darkGreen,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIngredientChip(
    String name,
    Color backgroundColor,
    Color foregroundColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: foregroundColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    if (_items.isEmpty || _recommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          title: 'Recettes anti-gaspillage',
          subtitle: 'Cuisinez avec les aliments déjà disponibles',
          icon: Icons.auto_awesome_rounded,
        ),
        const SizedBox(height: 14),
        ..._recommendations.map(_buildRecommendationCard),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Le pourcentage indique la correspondance des ingrédients, '
            'pas la quantité disponible.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showItemDialog({FridgeItemModel? item}) async {
    final isEditing = item != null;
    final nameController = TextEditingController(text: item?.name ?? '');
    final quantityController = TextEditingController(
      text: item?.quantity.toString() ?? '',
    );

    String selectedUnit = item?.unit ?? 'pieces';
    DateTime? selectedExpirationDate = item?.expirationDate;
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> saveItem() async {
              final name = nameController.text.trim();
              final quantity = double.tryParse(
                quantityController.text.trim().replaceAll(',', '.'),
              );

              if (name.isEmpty || quantity == null || quantity <= 0) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Veuillez saisir un nom et une quantité valide.',
                    ),
                  ),
                );
                return;
              }

              final messenger = ScaffoldMessenger.of(this.context);
              final navigator = Navigator.of(dialogContext);

              setDialogState(() {
                isSaving = true;
              });

              try {
                if (isEditing) {
                  await _fridgeService.updateFridgeItem(
                    itemId: item.id,
                    name: name,
                    quantity: quantity,
                    unit: selectedUnit,
                    expirationDate: selectedExpirationDate,
                  );
                } else {
                  await _fridgeService.addFridgeItem(
                    name: name,
                    quantity: quantity,
                    unit: selectedUnit,
                    expirationDate: selectedExpirationDate,
                  );
                }

                if (!mounted) return;

                navigator.pop();

                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      isEditing
                          ? 'Aliment modifié avec succès.'
                          : 'Aliment ajouté avec succès.',
                    ),
                  ),
                );

                await _loadItems();
              } catch (e) {
                if (!mounted) return;

                setDialogState(() {
                  isSaving = false;
                });

                messenger.showSnackBar(SnackBar(content: Text('Erreur : $e')));
              }
            }

            return AlertDialog(
              backgroundColor: AppColors.cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isEditing ? 'Modifier un aliment' : 'Ajouter un aliment',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nom de l’aliment',
                        hintText: 'Ex : Lait, Tomates, Riz...',
                        prefixIcon: const Icon(Icons.restaurant),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: quantityController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Quantité',
                        hintText: 'Ex : 2',
                        prefixIcon: const Icon(Icons.scale),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: selectedUnit,
                      decoration: InputDecoration(
                        labelText: 'Unité',
                        prefixIcon: const Icon(Icons.straighten),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'pieces',
                          child: Text('Pièces'),
                        ),
                        DropdownMenuItem(
                          value: 'kg',
                          child: Text('Kilogrammes (kg)'),
                        ),
                        DropdownMenuItem(
                          value: 'g',
                          child: Text('Grammes (g)'),
                        ),
                        DropdownMenuItem(value: 'L', child: Text('Litres (L)')),
                        DropdownMenuItem(
                          value: 'ml',
                          child: Text('Millilitres (ml)'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedUnit = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Date d’expiration',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF536357),
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate:
                                    selectedExpirationDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );

                              if (date != null) {
                                setDialogState(() {
                                  selectedExpirationDate = date;
                                });
                              }
                            },
                            icon: const Icon(Icons.calendar_month_rounded),
                            label: Text(
                              selectedExpirationDate == null
                                  ? 'Choisir une date'
                                  : _formatExpirationDate(
                                    selectedExpirationDate,
                                  ),
                            ),
                          ),
                          if (selectedExpirationDate != null)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  setDialogState(() {
                                    selectedExpirationDate = null;
                                  });
                                },
                                child: const Text('Supprimer la date'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              actions: [
                TextButton(
                  onPressed:
                      isSaving ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: isSaving ? null : saveItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child:
                      isSaving
                          ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : Text(isEditing ? 'Enregistrer' : 'Ajouter'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    quantityController.dispose();
  }

  Future<void> _deleteItem(FridgeItemModel item) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Supprimer cet aliment ?'),
          content: Text(
            'Voulez-vous vraiment supprimer "${item.name}" de votre réfrigérateur ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    try {
      await _fridgeService.deleteFridgeItem(item.id);

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text('Aliment supprimé avec succès.')),
      );

      await _loadItems();
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(SnackBar(content: Text('Erreur : $e')));
    }
  }

  Widget _buildItemCard(FridgeItemModel item) {
    final expirationColor = _expirationColor(item.expirationDate);
    final difference = _daysUntilExpiration(item.expirationDate);
    final isUrgent = difference != null && difference <= 3;
    final isExpired = difference != null && difference < 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color:
              isUrgent
                  ? expirationColor.withValues(alpha: 0.35)
                  : const Color(0xFFE9EDE8),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 49,
              height: 49,
              decoration: BoxDecoration(
                color:
                    isExpired
                        ? Colors.red.withValues(alpha: 0.08)
                        : AppColors.lightGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isExpired
                    ? Icons.warning_amber_rounded
                    : Icons.restaurant_rounded,
                color: isExpired ? Colors.red : AppColors.darkGreen,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF26372C),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${item.quantity} ${item.unit}',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 12,
                        color: expirationColor,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          _expirationLabel(item.expirationDate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: expirationColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Options',
              icon: Icon(Icons.more_vert_rounded, color: Colors.grey.shade600),
              onSelected: (value) {
                if (value == 'edit') {
                  _showItemDialog(item: item);
                } else if (value == 'delete') {
                  _deleteItem(item);
                }
              },
              itemBuilder:
                  (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 19),
                          SizedBox(width: 10),
                          Text('Modifier'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 19,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Supprimer',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _loadItems,
      color: AppColors.darkGreen,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        children: [
          const SizedBox(height: 65),
          Center(
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.kitchen_outlined,
                size: 57,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Votre réfrigérateur est vide',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF26372C),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'Ajoutez vos aliments pour suivre vos stocks, '
            'surveiller les dates d’expiration et découvrir '
            'des recettes adaptées.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: OutlinedButton.icon(
              onPressed: () => _showItemDialog(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajouter mon premier aliment'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.cloud_off_outlined,
                size: 37,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Impossible de charger votre réfrigérateur.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _loadItems,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.darkGreen),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_items.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadItems,
      color: AppColors.darkGreen,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildExpirationSummary(),
          const SizedBox(height: 26),
          _buildRecommendationsSection(),
          const SizedBox(height: 22),
          _buildSectionHeading(
            title: 'Mes aliments',
            subtitle: '${_items.length} aliments dans votre réfrigérateur',
            icon: Icons.inventory_2_outlined,
          ),
          const SizedBox(height: 14),
          ..._items.map(_buildItemCard),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [_buildHeader(), Expanded(child: _buildContent())],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemDialog(),
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Ajouter un aliment',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
