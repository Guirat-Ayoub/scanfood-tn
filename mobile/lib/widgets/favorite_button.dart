import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/favorite_service.dart';
import '../theme/app_colors.dart';

class FavoriteButton extends StatefulWidget {
  final ProductModel product;

  const FavoriteButton({super.key, required this.product});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  final FavoriteService _favoriteService = FavoriteService();

  bool _isFavorite = false;
  bool _isLoading = true;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    final isFavorite = await _favoriteService.isFavorite(
      widget.product.barcode,
    );

    if (!mounted) return;

    setState(() {
      _isFavorite = isFavorite;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      if (_isFavorite) {
        await _favoriteService.removeFavorite(widget.product.barcode);
      } else {
        await _favoriteService.addFavorite(widget.product);
      }

      if (!mounted) return;

      setState(() {
        _isFavorite = !_isFavorite;
        _isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite
                ? 'Produit ajouté aux favoris'
                : 'Produit retiré des favoris',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de modifier les favoris.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 48,
        width: 48,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    return IconButton(
      onPressed: _isUpdating ? null : _toggleFavorite,
      tooltip: _isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      icon: Icon(
        _isFavorite ? Icons.favorite : Icons.favorite_border,
        color: _isFavorite ? Colors.red : AppColors.darkGreen,
        size: 28,
      ),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.lightGreen,
        padding: const EdgeInsets.all(12),
      ),
    );
  }
}
