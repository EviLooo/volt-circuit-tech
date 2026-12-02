// lib/screens/search/search_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

typedef _Filters = ({
  String? categoryId,
  double? min,
  double? max,
  bool availableOnly,
});

const _emptyFilters = (
  categoryId: null,
  min: null,
  max: null,
  availableOnly: false,
);

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  Timer? _debounce;
  String vitrineName = '';
  List<ProductCategory> categories = [];
  _Filters _filters = _emptyFilters;
  Future<void>? _filterLoad;
  bool _filtersLoaded = false;
  bool _openingFilters = false;
  int _request = 0;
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
    super.dispose();
  }

  Future<void> _loadFilterData() {
    if (_filtersLoaded) return Future.value();
    return _filterLoad ??= _fetchFilterData().whenComplete(
      () => _filterLoad = null,
    );
  }

  Future<void> _fetchFilterData() async {
    try {
      final v = await supabase.from('vitrines').select('name');
      final c = await supabase
          .from('categories')
          .select()
          .eq('is_active', true)
          .order('name');
      if (!mounted) return;
      setState(() {
        vitrineName = v.isEmpty ? '' : str(v.first['name']);
        categories = c.map(ProductCategory.fromJson).toList();
        _filtersLoaded = true;
      });
    } catch (_) {
      // Search still works without the filter lists.
    }
  }

  void _onTyping(String _) {
    _debounce?.cancel();
    _request++;
    setState(() {
      loading = true;
      error = null;
    });
    _debounce = Timer(const Duration(milliseconds: 400), _search);
  }

  Future<void> _retry() async {
    await Future.wait([_loadFilterData(), _search()]);
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final request = ++_request;
    final filters = _filters;
    final word = _query.text.trim();
    setState(() {
      loading = true;
      error = null;
    });
    try {
      var q = supabase.from('products').select('*, category:categories(name)');
      if (word.isNotEmpty) q = q.ilike('name', '%$word%');
      if (filters.categoryId != null)
        q = q.eq('category_id', filters.categoryId!);
      if (filters.min != null) q = q.gte('price', filters.min!);
      if (filters.max != null) q = q.lte('price', filters.max!);
      if (filters.availableOnly) q = q.eq('is_available', true);
      final rows = await q.order('name');
      if (!mounted || request != _request) return;
      setState(() {
        results = rows.map(Product.fromJson).toList();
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

  int get _activeFilters =>
      (_filters.categoryId != null ? 1 : 0) +
      (_filters.min != null ? 1 : 0) +
      (_filters.max != null ? 1 : 0) +
      (_filters.availableOnly ? 1 : 0);

  Future<void> _openFilters() async {
    if (_openingFilters) return;
    _openingFilters = true;
    try {
      await _loadFilterData();
      if (!mounted) return;
      final applied = await showModalBottomSheet<_Filters>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _FilterSheet(
          filters: _filters,
          vitrineName: vitrineName,
          categories: categories,
          categoriesLoaded: _filtersLoaded,
        ),
      );
      if (!mounted || applied == null) return;
      _filters = applied;
      await _search();
    } finally {
      _openingFilters = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading) {
      body = const LoadingView();
    } else if (error != null) {
      body = ErrorView(message: error!, onRetry: _retry);
    } else if (results.isEmpty) {
      body = const EmptyView(
        icon: Icons.search_off,
        message: 'No products match your search.\nTry another word or clear the filters.',
      );
    } else {
      body = ProductGrid(products: results);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Row(
              children: [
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
              ],
            ),
          ),
          if (!loading && error == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${results.length} results',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.filters,
    required this.vitrineName,
    required this.categories,
    required this.categoriesLoaded,
  });

  final _Filters filters;
  final String vitrineName;
  final List<ProductCategory> categories;
  final bool categoriesLoaded;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  final _form = GlobalKey<FormState>();
  late final _min = TextEditingController(
    text: widget.filters.min?.toString() ?? '',
  );
  late final _max = TextEditingController(
    text: widget.filters.max?.toString() ?? '',
  );
  late String? _categoryId = widget.filters.categoryId;
  late bool _availableOnly = widget.filters.availableOnly;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  String? _validatePrice(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final price = double.tryParse(text);
    return price == null || !price.isFinite || price < 0
        ? 'Enter a valid price'
        : null;
  }

  void _apply() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop<_Filters>(context, (
      categoryId: _categoryId,
      min: double.tryParse(_min.text.trim()),
      max: double.tryParse(_max.text.trim()),
      availableOnly: _availableOnly,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Filters', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Vitrine',
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  widget.vitrineName.isEmpty
                      ? 'My vitrine'
                      : widget.vitrineName,
                ),
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    isExpanded: true,
                    isDense: true,
                    value: _categoryId,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All categories'),
                      ),
                      for (final c in widget.categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (v) => setState(() => _categoryId = v),
                  ),
                ),
              ),
              if (!widget.categoriesLoaded)
                const Text(
                  'Categories could not load. Reopen Filters to retry.',
                ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _min,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Min price (SAR)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validatePrice,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _max,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Max price (SAR)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final error = _validatePrice(value);
                        if (error != null) return error;
                        final min = double.tryParse(_min.text.trim());
                        final max = double.tryParse(value?.trim() ?? '');
                        return min != null && max != null && max < min
                            ? 'Below min price'
                            : null;
                      },
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available only'),
                value: _availableOnly,
                onChanged: (v) => setState(() => _availableOnly = v),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => setState(() {
                      _categoryId = null;
                      _availableOnly = false;
                      _min.clear();
                      _max.clear();
                      _form.currentState!.validate();
                    }),
                    child: const Text('Clear all'),
                  ),
                  const Spacer(),
                  FilledButton(onPressed: _apply, child: const Text('Apply')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
