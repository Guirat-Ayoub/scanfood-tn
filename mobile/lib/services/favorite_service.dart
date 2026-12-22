import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class FavoriteService {
  static const String _favoritesKey = 'favorite_products';

  Future<List<ProductModel>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];

    return favorites.map((item) {
      final Map<String, dynamic> json = jsonDecode(item);
      return ProductModel.fromJson(json);
    }).toList();
  }

  Future<void> addFavorite(ProductModel product) async {
    final favorites = await getFavorites();

    final alreadyExists = favorites.any(
      (item) => item.barcode == product.barcode,
    );

    if (alreadyExists) return;

    favorites.add(product);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _favoritesKey,
      favorites.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> removeFavorite(String barcode) async {
    final favorites = await getFavorites();

    favorites.removeWhere((item) => item.barcode == barcode);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _favoritesKey,
      favorites.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<bool> isFavorite(String barcode) async {
    final favorites = await getFavorites();

    return favorites.any((item) => item.barcode == barcode);
  }
}
