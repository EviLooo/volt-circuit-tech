// lib/screens/vitrines/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product product = widget.product; // show what we have, then refresh
  int quantity = 1;
  bool refreshing = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => refreshing = true);
    try {
      final row = await supabase.from('products')
          .select('*, category:categories(*)')
          .eq('id', widget.product.id)
          .single();
      product = Product.fromJson(row);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e));
    }
    if (mounted) setState(() => refreshing = false);
  }

  void _openImage() {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: Center(
          child: InteractiveViewer( // pinch to zoom
            child: AppImage(url: product.imageUrl, fit: BoxFit.contain),
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = product;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(p.name), actions: [FavoriteButton(product: p)]),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(children: [
          if (refreshing) const LinearProgressIndicator(),
          GestureDetector(
            onTap: _openImage,
            child: AppImage(url: p.imageUrl, height: 300, width: double.infinity),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: text.headlineSmall),
              const SizedBox(height: 8),
              Text(money(p.price), style: text.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 12),
              Wrap(spacing: 8, children: [
                if (p.categoryName.isNotEmpty)
                  Chip(avatar: const Icon(Icons.category, size: 18),
                      label: Text(p.categoryName)),
                Chip(
                  avatar: Icon(p.isAvailable ? Icons.check_circle : Icons.cancel,
                      color: p.isAvailable ? Colors.green : Colors.red, size: 18),
                  label: Text(p.isAvailable ? 'Available' : 'Out of stock'),
                ),
              ]),
              const SizedBox(height: 16),
              Text('Description', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(p.description, style: text.bodyLarge),
            ]),
          ),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            IconButton.outlined(
              icon: const Icon(Icons.remove),
              onPressed: quantity > 1 ? () => setState(() => quantity--) : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('$quantity', style: text.titleLarge),
            ),
            IconButton.outlined(
              icon: const Icon(Icons.add),
              onPressed: () => setState(() => quantity++),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(p.isAvailable ? 'Add to cart' : 'Out of stock'),
                onPressed: p.isAvailable
                    ? () => addToCart(context, p, quantity: quantity)
                    : null,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
