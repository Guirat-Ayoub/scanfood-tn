import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe_model.dart';

class RecipeService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  Future<List<RecipeModel>> getAllRecipes() async {
    final url = Uri.parse('$baseUrl/recipes/');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => RecipeModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Unable to retrieve recipes.');
  }

  Future<RecipeModel> getRecipeById(int recipeId) async {
    final url = Uri.parse('$baseUrl/recipes/$recipeId');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      return RecipeModel.fromJson(data);
    }

    if (response.statusCode == 404) {
      throw Exception('Recipe not found.');
    }

    throw Exception('Unable to retrieve recipe details.');
  }
}
