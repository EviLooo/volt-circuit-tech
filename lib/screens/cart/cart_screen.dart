// lib/screens/cart/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitrine_app/app.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<bool> _confirm(BuildContext context, String title, String body, String yes) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _submit(BuildContext context) async {
    final cart = context.read<CartProvider>();
    if (cart.hasUnavailable) {
      showMessage(context, 'Remove the out-of-stock items first.');
      return;
    }
    final ok = await _confirm(context, 'Submit this request?',
        '${cart.count} items, ${money(cart.total)}.\nNo payment needed. The seller will review your request.',
        'Submit');
    if (!ok || !context.mounted || cart.updating || cart.error != null) return;
    try {
      final order = await cart.submit();
      if (!context.mounted) return;
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => OrderConfirmationScreen(order: order)));
    } catch (e) {
      if (context.mounted) showMessage(context, friendlyError(e));
    }
  }

  Future<void> _clear(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final ok = await _confirm(context, 'Empty the cart?', 'All items will be removed.', 'Empty');
    if (!ok || !context.mounted) return;
    final err = await cart.clear();
    if (err != null && context.mounted) showMessage(context, err);
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final text = Theme.of(context).textTheme;
    Widget body;
    if (cart.loading && cart.items.isEmpty) {
      body = const LoadingView();
    } else if (cart.error != null) {
      body = ErrorView(message: cart.error!, onRetry: cart.load);
    } else if (cart.items.isEmpty) {
      body = const EmptyView(icon: Icons.shopping_cart_outlined,
          message: 'Your cart is empty.\nAdd products from the vitrine.');
    } else {
      body = RefreshIndicator(
        onRefresh: cart.load,
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
          if (cart.busy) const LinearProgressIndicator(),
          for (final item in cart.items) CartItemTile(item: item),
          const SizedBox(height: 8),
        ]),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('My cart'), actions: [
        if (cart.items.isNotEmpty)
          IconButton(icon: const Icon(Icons.delete_sweep_outlined), tooltip: 'Empty cart',
              onPressed: cart.updating || cart.error != null ? null : () => _clear(context)),
      ]),
      body: body,
      bottomNavigationBar: cart.items.isEmpty || cart.error != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Estimated total (${cart.count} items)', style: text.titleMedium),
                    Text(money(cart.total), style: text.titleLarge),
                  ]),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.send),
                      label: const Text('Submit request'),
                      onPressed: cart.updating ? null : () => _submit(context),
                    ),
                  ),
                ]),
              ),
            ),
    );
  }
}

class CartItemTile extends StatelessWidget {
  final CartItem item;
  const CartItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    Future<void> run(Future<String?> change) async {
      final err = await change;
      if (err != null && context.mounted) showMessage(context, err);
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AppImage(url: item.imageUrl, width: 80, height: 80),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${money(item.price)} each', style: Theme.of(context).textTheme.bodySmall),
              if (!item.isAvailable)
                const Text('Out of stock - please remove', style: TextStyle(color: Colors.red)),
              Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: 'Decrease quantity',
                  onPressed: cart.updating ? null : () => run(cart.setQuantity(item, item.quantity - 1)),
                ),
                Text('${item.quantity}', style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Increase quantity',
                  onPressed: cart.updating || !item.isAvailable
                      ? null
                      : () => run(cart.setQuantity(item, item.quantity + 1)),
                ),
                Text(money(item.subtotal), style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
            ]),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Remove',
            onPressed: cart.updating ? null : () => run(cart.remove(item)),
          ),
        ]),
      ),
    );
  }
}
