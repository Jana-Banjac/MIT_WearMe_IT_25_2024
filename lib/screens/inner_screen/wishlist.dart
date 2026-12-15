import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/providers/wishlist_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/empty_bag.dart';
import 'package:wearme/widgets/products/product_widget.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  static const routeName = '/WishlistScreen';

  @override
  Widget build(BuildContext context) {
    if (!context.watch<UserProvider>().isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Wishlist')),
        body: Center(
          child: FilledButton(
            onPressed: () => MyAppFunctions.requireLogin(context: context),
            child: const Text('Login to view wishlist'),
          ),
        ),
      );
    }
    final wishlist = context.watch<WishlistProvider>();
    final productProvider = context.watch<ProductsProvider>();
    final items = wishlist.getWishlists.values
        .where(
          (item) => productProvider.findByProductId(item.productId) != null,
        )
        .toList();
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
                fct: () => wishlist.clearLocalWishlist(),
              ),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: wishlist.error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Unable to sync your wishlist: ${wishlist.error}'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: wishlist.fetchWishlist,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : productProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : productProvider.error != null
              ? _ProductsErrorState(
                  message: productProvider.error!,
                  onRetry: productProvider.retry,
                )
              : items.isEmpty
                  ? const EmptyBagWidget(
                      icon: Icons.favorite_border,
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

class _ProductsErrorState extends StatelessWidget {
  const _ProductsErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Unable to load products: $message'),
              const SizedBox(height: 12),
              FilledButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      );
}
