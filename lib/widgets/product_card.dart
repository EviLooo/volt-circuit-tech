// lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  const ProductGrid({super.key, required this.products});
  @override
  Widget build(BuildContext context) => GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(), // lets pull-to-refresh work
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, childAspectRatio: 0.66,
            crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: products.length,
        itemBuilder: (context, i) => ProductCard(product: products[i]),
      );
}

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});
  @override
  Widget build(BuildContext context) {
    final p = product;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(child: AppImage(url: p.imageUrl)),
              Positioned(
                top: 4, right: 4,
                child: CircleAvatar(
                  backgroundColor: Colors.white70,
                  child: FavoriteButton(product: p),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(money(p.price)),
              Text(p.isAvailable ? 'Available' : 'Out of stock',
                  style: TextStyle(fontSize: 12,
                      color: p.isAvailable ? Colors.green : Colors.red)),
            ]),
          ),
        ]),
      ),
    );
  }
}
