// lib/providers/cart_provider.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitrine_app/app.dart';

class CartProvider extends ChangeNotifier {
  Cart cart = Cart.empty();
  bool loading = false; // first load
  bool busy = false;    // add / update / remove / submit in progress
  String? error;

  List<CartItem> get items => cart.items;
  int get count => cart.totalItems;
  double get total => cart.totalPrice;
  bool get hasUnavailable => items.any((i) => !i.isAvailable);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await _refresh();
    } catch (e) {
      error = friendlyError(e);
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _refresh() async {
    final res = await supabase.rpc('get_or_create_cart');
    final data = res is List ? (res.isEmpty ? null : res.first) : res;
    cart = data is Map ? Cart.fromJson(Map<String, dynamic>.from(data)) : Cart.empty();
  }

  /// Runs a change, then reloads the cart. Returns an error message or null.
  Future<String?> _change(Future<void> Function() action) async {
    busy = true;
    notifyListeners();
    try {
      await action();
      await _refresh();
      error = null;
      return null;
    } catch (e) {
      return friendlyError(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<String?> add(Product p, {int quantity = 1}) => _change(() async {
        if (cart.cartId.isEmpty) await _refresh();
        final existing = items.where((i) => i.productId == p.id).firstOrNull;
        if (existing != null) {
          await supabase.from('cart_items')
              .update({'quantity': existing.quantity + quantity})
              .eq('id', existing.itemId);
        } else {
          await supabase.from('cart_items').insert(
              {'cart_id': cart.cartId, 'product_id': p.id, 'quantity': quantity});
        }
      });

  Future<String?> setQuantity(CartItem item, int quantity) {
    if (quantity <= 0) return remove(item);
    return _change(() async {
      await supabase.from('cart_items').update({'quantity': quantity}).eq('id', item.itemId);
    });
  }

  Future<String?> remove(CartItem item) => _change(() async {
        await supabase.from('cart_items').delete().eq('id', item.itemId);
      });

  Future<String?> clear() => _change(() async {
        await supabase.from('cart_items').delete().eq('cart_id', cart.cartId);
      });

  /// Throws on failure (for example CART_EMPTY or PRODUCT_UNAVAILABLE).
  Future<Order> submit() async {
    busy = true;
    notifyListeners();
    try {
      final res = await supabase.rpc('submit_order');
      final data = res is List ? res.first : res;
      final order = Order.fromJson(Map<String, dynamic>.from(data as Map));
      await _refresh(); // the server emptied the cart
      return order;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

/// Used by every Add to cart button.
Future<void> addToCart(BuildContext context, Product p, {int quantity = 1}) async {
  if (!p.isAvailable) {
    showMessage(context, 'This product is out of stock');
    return;
  }
  final err = await context.read<CartProvider>().add(p, quantity: quantity);
  if (!context.mounted) return;
  showMessage(context, err ?? 'Added $quantity x ${p.name} to your cart');
}
