import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/providers/wishlist_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/empty_bag.dart';
import 'package:wearme/widgets/products/product_widget.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  static const routeName = '/WishlistScreen';

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    final productProvider = context.watch<ProductsProvider>();
    final items = wishlist.getWishlists.values.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('Wishlist (${items.length})'),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Clear wishlist',
              onPressed: () => MyAppFunctions.showErrorOrWarningDialog(
                context: context,
                subtitle: 'Remove all products from your wishlist?',
                isError: false,
                fct: wishlist.clearLocalWishlist,
              ),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyBagWidget(
              imagePath: 'assets/user/bag/bag.png',
              title: 'Your wishlist is empty',
              subtitle: 'Save products you like here',
              buttonText: 'Continue shopping',
            )
          : DynamicHeightGridView(
              itemCount: items.length,
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              builder: (context, index) {
                final product =
                    productProvider.findByProductId(items[index].productId);
                return product == null
                    ? const SizedBox.shrink()
                    : ProductWidget(product: product);
              },
            ),
    );
  }
}
