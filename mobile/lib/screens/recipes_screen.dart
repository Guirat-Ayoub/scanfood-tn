import 'package:flutter/material.dart';

import '../models/recipe_model.dart';
import '../services/recipe_service.dart';
import '../theme/app_colors.dart';
import 'recipe_details_screen.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final RecipeService _recipeService = RecipeService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<RecipeModel>> _recipesFuture;

  String _searchQuery = '';
  String? _selectedCuisine;
  String? _selectedDifficulty;
  double _maxCookingTime = 120;
  final Set<String> _selectedIngredients = {};
  bool _hideUnmatchedRecipes = false;
  bool _filtersExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadRecipes() {
    _recipesFuture = _recipeService.getAllRecipes();
  }

  Future<void> _refreshRecipes() async {
    setState(_loadRecipes);
    await _recipesFuture;
  }

  void _openRecipeDetails(RecipeModel recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RecipeDetailsScreen(recipe: recipe)),
    );
  }

  List<RecipeIngredientModel> _getRequiredIngredients(RecipeModel recipe) {
    return recipe.ingredients
        .where(
          (ingredient) => ingredient.unit?.trim().toLowerCase() != 'optional',
        )
        .toList();
  }

  List<String> _getMissingIngredients(RecipeModel recipe) {
    final requiredIngredients = _getRequiredIngredients(recipe);

    return requiredIngredients
        .where(
          (ingredient) =>
              !_selectedIngredients.contains(
                ingredient.name.trim().toLowerCase(),
              ),
        )
        .map((ingredient) => ingredient.name)
        .toList();
  }

  int _getMatchPercentage(RecipeModel recipe) {
    final requiredIngredients = _getRequiredIngredients(recipe);

    if (requiredIngredients.isEmpty) return 100;

    final availableCount =
        requiredIngredients.where((ingredient) {
          return _selectedIngredients.contains(
            ingredient.name.trim().toLowerCase(),
          );
        }).length;

    return ((availableCount / requiredIngredients.length) * 100).round();
  }

  List<RecipeModel> _filterRecipes(List<RecipeModel> recipes) {
    final filtered =
        recipes.where((recipe) {
          final query = _searchQuery.toLowerCase();

          final matchesSearch =
              query.isEmpty ||
              recipe.name.toLowerCase().contains(query) ||
              (recipe.description?.toLowerCase().contains(query) ?? false) ||
              recipe.cuisine.toLowerCase().contains(query);

          final matchesCuisine =
              _selectedCuisine == null || recipe.cuisine == _selectedCuisine;

          final matchesDifficulty =
              _selectedDifficulty == null ||
              recipe.difficulty == _selectedDifficulty;

          final totalTime =
              recipe.preparationTimeMinutes + recipe.cookingTimeMinutes;

          final matchesTime =
              _maxCookingTime == 120 || totalTime <= _maxCookingTime;

          final matchesIngredients =
              _selectedIngredients.isEmpty ||
              !_hideUnmatchedRecipes ||
              _getMatchPercentage(recipe) > 0;

          return matchesSearch &&
              matchesCuisine &&
              matchesDifficulty &&
              matchesTime &&
              matchesIngredients;
        }).toList();

    if (_selectedIngredients.isNotEmpty) {
      filtered.sort(
        (a, b) => _getMatchPercentage(b).compareTo(_getMatchPercentage(a)),
      );
    }

    return filtered;
  }

  bool get _hasActiveFilters =>
      _selectedCuisine != null ||
      _selectedDifficulty != null ||
      _maxCookingTime != 120 ||
      _selectedIngredients.isNotEmpty ||
      _hideUnmatchedRecipes;

  void _clearFilters() {
    setState(() {
      _selectedCuisine = null;
      _selectedDifficulty = null;
      _maxCookingTime = 120;
      _selectedIngredients.clear();
      _hideUnmatchedRecipes = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        title: const Text(
          'Recettes tunisiennes',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _refreshRecipes,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualiser',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<RecipeModel>>(
        future: _recipesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.darkGreen),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          final recipes = snapshot.data ?? [];

          if (recipes.isEmpty) {
            return _buildEmptyState();
          }

          final cuisines =
              recipes
                  .map((recipe) => recipe.cuisine)
                  .where((value) => value.isNotEmpty)
                  .toSet()
                  .toList()
                ..sort();

          final difficulties =
              recipes
                  .map((recipe) => recipe.difficulty)
                  .where((value) => value.isNotEmpty)
                  .toSet()
                  .toList()
                ..sort();

          final availableIngredients =
              recipes
                  .expand((recipe) => recipe.ingredients)
                  .map((ingredient) => ingredient.name.trim())
                  .where((name) => name.isNotEmpty)
                  .toSet()
                  .toList()
                ..sort();

          final filteredRecipes = _filterRecipes(recipes);

          return RefreshIndicator(
            color: AppColors.darkGreen,
            onRefresh: _refreshRecipes,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _buildHeroHeader(recipes.length),
                const SizedBox(height: 22),
                _buildSearchField(),
                const SizedBox(height: 14),
                _buildFilterHeader(),
                if (_filtersExpanded) ...[
                  const SizedBox(height: 12),
                  _buildFilterPanel(
                    cuisines,
                    difficulties,
                    availableIngredients,
                  ),
                ],
                const SizedBox(height: 22),
                _buildResultsHeader(filteredRecipes.length),
                const SizedBox(height: 14),
                if (filteredRecipes.isEmpty)
                  _buildNoResultsState()
                else
                  ...filteredRecipes.map(_buildRecipeCard),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroHeader(int recipeCount) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.darkGreen, Color(0xFF24734C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'SAVEURS DE TUNISIE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Découvrez nos recettes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$recipeCount recettes pour inspirer vos repas',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() => _searchQuery = value);
      },
      decoration: InputDecoration(
        hintText: 'Rechercher une recette...',
        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.darkGreen,
        ),
        suffixIcon:
            _searchQuery.isNotEmpty
                ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  icon: const Icon(Icons.close_rounded),
                )
                : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.darkGreen.withValues(alpha: 0.07),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkGreen, width: 1.3),
        ),
      ),
    );
  }

  Widget _buildFilterHeader() {
    return InkWell(
      onTap: () {
        setState(() => _filtersExpanded = !_filtersExpanded);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.darkGreen.withValues(alpha: 0.07),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.tune_rounded,
              color: AppColors.darkGreen,
              size: 21,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Filtres et ingrédients',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            if (_hasActiveFilters)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Actifs',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Icon(
              _filtersExpanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: AppColors.darkGreen,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPanel(
    List<String> cuisines,
    List<String> difficulties,
    List<String> availableIngredients,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkGreen.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterLabel('Cuisine'),
          const SizedBox(height: 8),
          _buildDropdown(
            value: _selectedCuisine,
            hint: 'Toutes les cuisines',
            values: cuisines,
            onChanged: (value) {
              setState(() => _selectedCuisine = value);
            },
          ),
          const SizedBox(height: 16),
          _buildFilterLabel('Difficulté'),
          const SizedBox(height: 8),
          _buildDropdown(
            value: _selectedDifficulty,
            hint: 'Tous les niveaux',
            values: difficulties,
            onChanged: (value) {
              setState(() => _selectedDifficulty = value);
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _buildFilterLabel('Temps de préparation'),
              const Spacer(),
              Text(
                _maxCookingTime == 120
                    ? 'Sans limite'
                    : '${_maxCookingTime.round()} min',
                style: const TextStyle(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Slider(
            value: _maxCookingTime,
            min: 15,
            max: 120,
            divisions: 7,
            activeColor: AppColors.darkGreen,
            inactiveColor: AppColors.lightGreen,
            onChanged: (value) {
              setState(() => _maxCookingTime = value);
            },
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Mes ingrédients disponibles',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              if (_selectedIngredients.isNotEmpty)
                TextButton(
                  onPressed: () {
                    setState(_selectedIngredients.clear);
                  },
                  child: const Text(
                    'Effacer',
                    style: TextStyle(
                      color: AppColors.orange,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Sélectionnez les ingrédients que vous avez chez vous.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _buildIngredientChips(availableIngredients),
          ),
          if (_selectedIngredients.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                activeColor: AppColors.darkGreen,
                title: const Text(
                  'Masquer les recettes sans correspondance',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                value: _hideUnmatchedRecipes,
                onChanged: (value) {
                  setState(() => _hideUnmatchedRecipes = value);
                },
              ),
            ),
          ],
          if (_hasActiveFilters) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('Réinitialiser les filtres'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.darkGreen,
                  side: BorderSide(
                    color: AppColors.darkGreen.withValues(alpha: 0.25),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildIngredientChips(List<String> availableIngredients) {
    return availableIngredients.map((name) {
      final normalized = name.toLowerCase();
      final selected = _selectedIngredients.contains(normalized);

      return FilterChip(
        label: Text(name),
        selected: selected,
        showCheckmark: false,
        backgroundColor: AppColors.cream,
        selectedColor: AppColors.lightGreen,
        side: BorderSide(
          color:
              selected
                  ? AppColors.darkGreen
                  : AppColors.darkGreen.withValues(alpha: 0.10),
        ),
        labelStyle: TextStyle(
          color: AppColors.darkGreen,
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        onSelected: (value) {
          setState(() {
            if (value) {
              _selectedIngredients.add(normalized);
            } else {
              _selectedIngredients.remove(normalized);
            }
          });
        },
      );
    }).toList();
  }

  Widget _buildFilterLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.darkGreen,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> values,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.cream,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      hint: Text(hint, style: const TextStyle(fontSize: 12)),
      items: [
        DropdownMenuItem<String>(value: null, child: Text(hint)),
        ...values.map(
          (item) => DropdownMenuItem<String>(value: item, child: Text(item)),
        ),
      ],
      onChanged: onChanged,
    );
  }

  Widget _buildResultsHeader(int count) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Toutes les recettes',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count résultat${count > 1 ? 's' : ''}',
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecipeCard(RecipeModel recipe) {
    final requiredIngredients = _getRequiredIngredients(recipe);
    final missingIngredients = _getMissingIngredients(recipe);
    final matchPercentage = _getMatchPercentage(recipe);
    final availableCount =
        requiredIngredients.length - missingIngredients.length;
    final totalTime = recipe.preparationTimeMinutes + recipe.cookingTimeMinutes;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkGreen.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _openRecipeDetails(recipe),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRecipeImage(recipe),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          recipe.name,
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (_selectedIngredients.isNotEmpty)
                        _buildMatchBadge(matchPercentage),
                    ],
                  ),
                  if (recipe.description != null &&
                      recipe.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      recipe.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 14,
                    runSpacing: 10,
                    children: [
                      _buildInfo(Icons.schedule_rounded, '$totalTime min'),
                      _buildInfo(
                        Icons.signal_cellular_alt_rounded,
                        recipe.difficulty,
                      ),
                      _buildInfo(Icons.public_rounded, recipe.cuisine),
                      _buildInfo(
                        Icons.people_outline_rounded,
                        '${recipe.servings} pers.',
                      ),
                    ],
                  ),
                  if (_selectedIngredients.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.shopping_basket_outlined,
                                color: AppColors.darkGreen,
                                size: 16,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  '$availableCount / ${requiredIngredients.length} ingrédients disponibles',
                                  style: const TextStyle(
                                    color: AppColors.darkGreen,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: matchPercentage / 100,
                              minHeight: 6,
                              backgroundColor: AppColors.lightGreen,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          if (missingIngredients.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Manquant : ${missingIngredients.join(', ')}',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 11,
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Vous avez tous les ingrédients nécessaires !',
                              style: TextStyle(
                                color: AppColors.darkGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Voir la recette',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.darkGreen,
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeImage(RecipeModel recipe) {
    if (recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Image.network(
          recipe.imageUrl!,
          height: 175,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
        ),
      );
    }

    return _buildImagePlaceholder();
  }

  Widget _buildImagePlaceholder() {
    return Container(
      height: 145,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: const Icon(
        Icons.restaurant_rounded,
        color: AppColors.darkGreen,
        size: 48,
      ),
    );
  }

  Widget _buildMatchBadge(int percentage) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$percentage% match',
        style: const TextStyle(
          color: AppColors.darkGreen,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildInfo(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: AppColors.darkGreen.withValues(alpha: 0.65),
          size: 15,
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.orange,
              size: 48,
            ),
            const SizedBox(height: 14),
            const Text(
              'Impossible de charger les recettes',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vérifiez votre connexion et réessayez.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _refreshRecipes,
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.menu_book_rounded,
              color: AppColors.darkGreen,
              size: 52,
            ),
            const SizedBox(height: 14),
            const Text(
              'Aucune recette disponible',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Les recettes apparaîtront ici dès qu’elles seront disponibles.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: AppColors.darkGreen,
            size: 42,
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucune recette trouvée',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Essayez de modifier votre recherche ou vos filtres.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _clearFilters,
            child: const Text(
              'Réinitialiser',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
