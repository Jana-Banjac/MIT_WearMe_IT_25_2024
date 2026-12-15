import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/screens/cart/bottom_checkout.dart';
import 'package:wearme/screens/cart/cart_widget.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/empty_bag.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const routeName = '/CartScreen';

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final productsProvider = context.watch<ProductsProvider>();
    final items = cartProvider.getCartitems.values
        .where(
          (item) => productsProvider.findByProductId(item.productId) != null,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('Cart(${items.length})'),
        actions: [
          if (cartProvider.getCartitems.isNotEmpty)
            IconButton(
              tooltip: 'Clear cart',
              onPressed: () => MyAppFunctions.showErrorOrWarningDialog(
                context: context,
                subtitle: 'Remove all items from your cart?',
                isError: false,
                fct: () => cartProvider.clearLocalCart(),
              ),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: productsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : cartProvider.error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Unable to sync your cart: ${cartProvider.error}'),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: cartProvider.fetchCart,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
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
              : items.isEmpty
                  ? const EmptyBagWidget(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Your cart is empty',
                      subtitle: 'Add products to your cart',
                      buttonText: 'Shop now',
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final product = productsProvider.findByProductId(
                                item.productId,
                              );
                              if (product == null)
                                return const SizedBox.shrink();
                              return CartWidget(
                                cartItem: item,
                                product: product,
                              );
                            },
                          ),
                        ),
                        BottomCheckoutWidget(cartItems: items),
                      ],
                    ),
    );
  }
}
