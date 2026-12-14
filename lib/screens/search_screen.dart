import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/app_constants.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/widgets/products/product_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static const routeName = '/SearchScreen';

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _category;
  String? _size;
  String? _brand;
  RangeValues? _priceRange;
  bool _routeArgumentRead = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeArgumentRead) return;
    _routeArgumentRead = true;
    final argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is String) _category = argument;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsProvider = context.watch<ProductsProvider>();
    final products = productsProvider.filterProducts(
      category: _category,
      size: _size,
      brand: _brand,
      priceRange: _priceRange,
      searchText: _searchController.text,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search products',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Filter products',
                  onPressed: products.isEmpty ||
                          productsProvider.isLoading ||
                          productsProvider.error != null
                      ? null
                      : () => _showFilters(productsProvider),
                  icon: const Icon(Icons.filter_list),
                ),
              ],
            ),
          ),
          if (!productsProvider.isLoading && productsProvider.error == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('${products.length} products found'),
              ),
            ),
          Expanded(
            child: productsProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : productsProvider.error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Unable to load products: ${productsProvider.error}',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: productsProvider.retry,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : products.isEmpty
                        ? const Center(child: Text('No products found'))
                        : DynamicHeightGridView(
                            itemCount: products.length,
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            builder: (context, index) =>
                                ProductWidget(product: products[index]),
                          ),
          ),
        ],
      ),
    );
  }

  Future<void> _showFilters(ProductsProvider productsProvider) async {
    var category = _category;
    var size = _size;
    var brand = _brand;
    final minPrice = productsProvider.minPrice;
    final maxPrice = productsProvider.maxPrice;
    final currentPriceRange = _priceRange;
    var priceRange = currentPriceRange == null
        ? RangeValues(minPrice, maxPrice)
        : RangeValues(
            currentPriceRange.start.clamp(minPrice, maxPrice).toDouble(),
            currentPriceRange.end.clamp(minPrice, maxPrice).toDouble(),
          );
    final brands = productsProvider.getProducts.values
        .map((product) => product.productBrand)
        .toSet()
        .toList()
      ..sort();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.viewInsetsOf(context).bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Filter products',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                const Text('Category'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final value in AppConstants.productCategories)
                      FilterChip(
                        label: Text(value),
                        selected: category == value,
                        onSelected: (selected) => setSheetState(
                          () => category = selected ? value : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Size'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final value in AppConstants.sizesList)
                      FilterChip(
                        label: Text(value),
                        selected: size == value,
                        onSelected: (selected) => setSheetState(
                          () => size = selected ? value : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: brand,
                  decoration: const InputDecoration(labelText: 'Brand'),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('All brands'),
                    ),
                    for (final value in brands)
                      DropdownMenuItem(value: value, child: Text(value)),
                  ],
                  onChanged: (value) => setSheetState(() => brand = value),
                ),
                const SizedBox(height: 16),
                if (productsProvider.minPrice == productsProvider.maxPrice)
                  Text('Price: ${productsProvider.minPrice.round()} RSD')
                else ...[
                  Text(
                    'Price: ${priceRange.start.round()}–'
                    '${priceRange.end.round()} RSD',
                  ),
                  RangeSlider(
                    min: productsProvider.minPrice,
                    max: productsProvider.maxPrice,
                    values: priceRange,
                    onChanged: (values) =>
                        setSheetState(() => priceRange = values),
                  ),
                ],
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _category = null;
                          _size = null;
                          _brand = null;
                          _priceRange = null;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: const Text('Reset'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _category = category;
                          _size = size;
                          _brand = brand;
                          _priceRange = priceRange;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
