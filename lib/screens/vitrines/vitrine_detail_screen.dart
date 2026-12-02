// lib/screens/vitrines/vitrine_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class VitrineDetailScreen extends StatefulWidget {
  final Vitrine vitrine;
  const VitrineDetailScreen({super.key, required this.vitrine});
  @override
  State<VitrineDetailScreen> createState() => _VitrineDetailScreenState();
}

class _VitrineDetailScreenState extends State<VitrineDetailScreen> {
  List<ProductCategory> categories = [];
  List<Product> products = [];
  String? selectedCategory; // null = All
  bool loading = true;
  String? error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() => _pick(selectedCategory, reloadCategories: true);

  Future<void> _pick(String? categoryId, {bool reloadCategories = false}) async {
    final request = ++_request;
    setState(() { selectedCategory = categoryId; loading = true; error = null; });
    try {
      var nextCategories = categories;
      if (reloadCategories) {
        final rows = await supabase.from('categories').select()
            .eq('is_active', true).order('name');
        if (!mounted || request != _request) return;
        nextCategories = rows.map(ProductCategory.fromJson).toList();
      }
      var query = supabase.from('products').select('*, category:categories(name)');
      if (categoryId != null) query = query.eq('category_id', categoryId);
      final rows = await query.order('created_at', ascending: false);
      if (!mounted || request != _request) return;
      setState(() {
        categories = nextCategories;
        products = rows.map(Product.fromJson).toList();
        loading = false;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        error = friendlyError(e);
        loading = false;
      });
    }
  }

  void _showContact() {
    final v = widget.vitrine;
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text('Contact ${v.name}',
              style: const TextStyle(fontWeight: FontWeight.bold))),
          ListTile(leading: const Icon(Icons.phone), title: Text(v.phone)),
          ListTile(leading: const Icon(Icons.email_outlined), title: Text(v.email)),
          ListTile(leading: const Icon(Icons.location_on_outlined), title: Text(v.address)),
        ]),
      ),
    );
  }

  Widget _chip(String label, String? id) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selectedCategory == id,
          onSelected: loading && categories.isEmpty ? null : (_) => _pick(id),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final v = widget.vitrine;
    Widget productsArea;
    if (loading) {
      productsArea = const LoadingView();
    } else if (products.isEmpty) {
      productsArea = const EmptyView(
          icon: Icons.inventory_2_outlined, message: 'No products in this category');
    } else {
      productsArea = RefreshIndicator(
          onRefresh: () => _pick(selectedCategory), child: ProductGrid(products: products));
    }
    return Scaffold(
      appBar: AppBar(title: Text(v.name), actions: [
        IconButton(icon: const Icon(Icons.info_outline), tooltip: 'Contact info',
            onPressed: _showContact),
      ]),
      body: error != null
          ? ErrorView(message: error!, onRetry: _loadAll)
          : Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AppImage(url: v.logoUrl, width: 56, height: 56),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(v.description, maxLines: 3,
                      overflow: TextOverflow.ellipsis)),
                ]),
              ),
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  children: [
                    _chip('All', null),
                    for (final c in categories) _chip(c.name, c.id),
                  ],
                ),
              ),
              Expanded(child: productsArea),
            ]),
    );
  }
}
