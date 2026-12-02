// lib/screens/favorites/favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitrine_app/app.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<FavoritesProvider>();
    Widget body;
    if (favs.loading && favs.items.isEmpty) {
      body = const LoadingView();
    } else if (favs.error != null && favs.items.isEmpty) {
      body = ErrorView(message: favs.error!, onRetry: favs.load);
    } else if (favs.items.isEmpty) {
      body = const EmptyView(icon: Icons.favorite_border,
          message: 'No favorites yet.\nTap the heart on any product to save it here.');
    } else {
      body = RefreshIndicator(onRefresh: favs.load, child: ProductGrid(products: favs.items));
    }
    return Scaffold(
      appBar: AppBar(title: Text('Favorites (${favs.items.length})')),
      body: body,
    );
  }
}
