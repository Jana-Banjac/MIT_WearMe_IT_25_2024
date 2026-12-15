import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/cart_model.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/screens/checkout/checkout_screen.dart';

class BottomCheckoutWidget extends StatelessWidget {
  const BottomCheckoutWidget({super.key, required this.cartItems});

  final List<CartModel> cartItems;

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final total = cartProvider.getTotal(
      productsProvider: context.watch<ProductsProvider>(),
    );
    final uniqueProductCount =
        cartItems.map((item) => item.productId).toSet().length;
    final hasOutOfStockItem = cartItems.any((item) {
      final product =
          context.read<ProductsProvider>().findByProductId(item.productId);
      return product == null || product.productQuantity < item.quantity;
    });
    return Material(
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasOutOfStockItem)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'One or more items are out of stock. Update quantities '
                      'before checkout.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total ($uniqueProductCount products / '
                          '${cartProvider.getQty()} items)',
                        ),
                        Text(
                          '${total.toStringAsFixed(0)} RSD',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: hasOutOfStockItem
                        ? null
                        : () {
                            if (!MyAppFunctions.requireLogin(
                              context: context,
                            )) {
                              return;
                            }
                            Navigator.pushNamed(
                              context,
                              CheckoutScreen.routeName,
                            );
                          },
                    child: const Text('Checkout'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
