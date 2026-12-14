import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/cart_model.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/services/my_app_functions.dart';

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
    return Material(
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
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
                onPressed: () {
                  if (!MyAppFunctions.requireLogin(context: context)) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Checkout will be available later'),
                    ),
                  );
                },
                child: const Text('Checkout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
