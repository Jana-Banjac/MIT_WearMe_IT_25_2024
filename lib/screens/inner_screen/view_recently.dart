import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/providers/viewed_recently_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/empty_bag.dart';
import 'package:wearme/widgets/products/product_widget.dart';

class ViewedRecentlyScreen extends StatelessWidget {
  const ViewedRecentlyScreen({super.key});

  static const routeName = '/ViewedRecentlyScreen';

  @override
  Widget build(BuildContext context) {
    final viewed = context.watch<ViewedRecentlyProvider>();
    final productProvider = context.watch<ProductsProvider>();
    final items = viewed.getViewedProducts.values
        .where(
          (item) => productProvider.findByProductId(item.productId) != null,
        )
        .toList()
        .reversed
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('Viewed recently (${items.length})'),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Clear viewed products',
              onPressed: () => MyAppFunctions.showErrorOrWarningDialog(
                context: context,
                subtitle: 'Clear your viewed products?',
                isError: false,
                fct: viewed.clearViewed,
              ),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: productProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : productProvider.error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Unable to load products: ${productProvider.error}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: productProvider.retry,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : items.isEmpty
                  ? const EmptyBagWidget(
                      icon: Icons.history,
                      title: 'Nothing viewed yet',
                      subtitle: 'Products you view will appear here',
                      buttonText: 'Continue shopping',
                    )
                  : DynamicHeightGridView(
                      itemCount: items.length,
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      builder: (context, index) {
                        final product = productProvider
                            .findByProductId(items[index].productId);
                        return product == null
                            ? const SizedBox.shrink()
                            : ProductWidget(product: product);
                      },
                    ),
    );
  }
}
