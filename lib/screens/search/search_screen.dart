// lib/screens/search/search_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  Timer? _debounce;
  String vitrineName = '';
  List<ProductCategory> categories = [];
  String? categoryId;
  bool availableOnly = false;
  List<Product> results = [];
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadFilterData();
    _search(); // show all products at first
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _loadFilterData() async {
    try {
      final v = await supabase.from('vitrines').select('name');
      final c = await supabase.from('categories').select()
          .eq('is_active', true).order('name');
      if (!mounted) return;
      setState(() {
        vitrineName = v.isEmpty ? '' : str(v.first['name']);
        categories = c.map((j) => ProductCategory.fromJson(j)).toList();
      });
    } catch (_) {
      // Search still works without the filter lists.
    }
  }

  void _onTyping(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _search);
  }

  Future<void> _search() async {
    final min = double.tryParse(_min.text.trim());
    final max = double.tryParse(_max.text.trim());
    if (min != null && max != null && min > max) {
      showMessage(context, 'Min price must be less than or equal to max price');
      return;
    }
    setState(() { loading = true; error = null; });
    try {
      var q = supabase.from('products').select('*, category:categories(name)');
      final word = _query.text.trim();
      if (word.isNotEmpty) q = q.ilike('name', '%$word%');
      if (categoryId != null) q = q.eq('category_id', categoryId!);
      if (min != null) q = q.gte('price', min);
      if (max != null) q = q.lte('price', max);
      if (availableOnly) q = q.eq('is_available', true);
      final rows = await q.order('name');
      results = rows.map((j) => Product.fromJson(j)).toList();
    } catch (e) {
      error = friendlyError(e);
    }
    if (mounted) setState(() => loading = false);
  }

  int get _activeFilters =>
      (categoryId != null ? 1 : 0) +
      (_min.text.trim().isNotEmpty ? 1 : 0) +
      (_max.text.trim().isNotEmpty ? 1 : 0) +
      (availableOnly ? 1 : 0);

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Filters', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              // Vitrine: the API only returns your group's vitrine, so it is fixed.
              InputDecorator(
                decoration: const InputDecoration(labelText: 'Vitrine', border: OutlineInputBorder()),
                child: Text(vitrineName.isEmpty ? 'My vitrine' : vitrineName),
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    isExpanded: true,
                    isDense: true,
                    value: categoryId,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All categories')),
                      for (final c in categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (v) => setSheet(() => categoryId = v),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _min,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Min price (SAR)', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _max,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Max price (SAR)', border: OutlineInputBorder()),
                  ),
                ),
              ]),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available only'),
                value: availableOnly,
                onChanged: (v) => setSheet(() => availableOnly = v),
              ),
              Row(children: [
                TextButton(
                  onPressed: () => setSheet(() {
                    categoryId = null;
                    availableOnly = false;
                    _min.clear();
                    _max.clear();
                  }),
                  child: const Text('Clear all'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _search();
                  },
                  child: const Text('Apply'),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading) {
      body = const LoadingView();
    } else if (error != null) {
      body = ErrorView(message: error!, onRetry: _search);
    } else if (results.isEmpty) {
      body = const EmptyView(icon: Icons.search_off,
          message: 'No products match your search.\nTry another word or clear the filters.');
    } else {
      body = ProductGrid(products: results);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _query,
                onChanged: _onTyping,
                onSubmitted: (_) => _search(),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search products',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _query.clear();
                      _search();
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Badge(
              isLabelVisible: _activeFilters > 0,
              label: Text('$_activeFilters'),
              child: IconButton.filledTonal(
                icon: const Icon(Icons.tune),
                tooltip: 'Filters',
                onPressed: _openFilters,
              ),
            ),
          ]),
        ),
        if (!loading && error == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('${results.length} results',
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          ),
        Expanded(child: body),
      ]),
    );
  }
}
