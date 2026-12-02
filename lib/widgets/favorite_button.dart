// lib/widgets/favorite_button.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitrine_app/app.dart';

class FavoriteButton extends StatelessWidget {
  final Product product;
  const FavoriteButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final fav = favorites.isFavorite(product.id);
    return IconButton(
      visualDensity: VisualDensity.compact,
      icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
          color: fav ? Colors.red : Colors.grey.shade800),
      tooltip: fav ? 'Remove from favorites' : 'Add to favorites',
      onPressed: favorites.loading || favorites.saving ? null : () async {
        final err = await favorites.toggle(product);
        if (!context.mounted) return;
        showMessage(context, err ?? (fav ? 'Removed from favorites' : 'Added to favorites'));
      },
    );
  }
}
