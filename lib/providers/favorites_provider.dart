// lib/providers/favorites_provider.dart
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class FavoritesProvider extends ChangeNotifier {
  final Map<String, Product> _items = {};
  List<Product> get items => _items.values.toList();
  bool isFavorite(String productId) => _items.containsKey(productId);
  bool loading = false;
  bool saving = false;
  bool _disposed = false;
  String? error;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    if (loading || saving) return;
    loading = true;
    error = null;
    _notify();
    try {
      final rows = await supabase.from('favorites').select('id, product:products(*)');
      _items.clear();
      for (final r in rows) {
        final p = r['product'];
        if (p is Map) {
          final product = Product.fromJson(Map<String, dynamic>.from(p));
          _items[product.id] = product;
        }
      }
    } catch (e) {
      error = friendlyError(e);
    }
    loading = false;
    _notify();
  }

  /// Returns an error message, or null when it worked.
  Future<String?> toggle(Product p) async {
    if (loading || saving) return 'Favorites are updating.';
    if (error != null) return 'Open Favorites and retry loading them first.';
    saving = true;
    final wasFav = isFavorite(p.id);
    // 1. Update the screen instantly.
    if (wasFav) {
      _items.remove(p.id);
    } else {
      _items[p.id] = p;
    }
    _notify();
    // 2. Tell the server.
    try {
      if (wasFav) {
        await supabase.from('favorites').delete().eq('product_id', p.id);
      } else {
        await supabase.from('favorites').insert({'product_id': p.id});
      }
      return null;
    } catch (e) {
      // 3. Server failed: undo.
      if (wasFav) {
        _items[p.id] = p;
      } else {
        _items.remove(p.id);
      }
      return friendlyError(e);
    } finally {
      saving = false;
      _notify();
    }
  }
}
