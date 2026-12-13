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
    final items = cartProvider.getCartitems.values.toList();
    final productsProvider = context.watch<ProductsProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Cart(${items.length})'),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Clear cart',
              onPressed: () => MyAppFunctions.showErrorOrWarningDialog(
                context: context,
                subtitle: 'Remove all items from your cart?',
                isError: false,
                fct: cartProvider.clearLocalCart,
              ),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyBagWidget(
              imagePath: 'assets/user/bag/bag.png',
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
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final product = productsProvider.findByProductId(
                        item.productId,
                      );
                      if (product == null) return const SizedBox.shrink();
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
