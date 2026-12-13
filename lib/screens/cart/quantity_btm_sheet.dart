import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/cart_provider.dart';

class QuantityBottomSheetWidget extends StatelessWidget {
  const QuantityBottomSheetWidget({
    super.key,
    required this.cartKey,
    required this.currentQty,
    required this.stock,
  });

  final String cartKey;
  final int currentQty;
  final int stock;

  @override
  Widget build(BuildContext context) {
    final maxQty = stock.clamp(1, 10);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Select quantity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          for (var quantity = 1; quantity <= maxQty; quantity++)
            ListTile(
              title: Text(quantity.toString()),
              trailing: quantity == currentQty ? const Icon(Icons.check) : null,
              onTap: () {
                context.read<CartProvider>().updateQty(
                      cartKey: cartKey,
                      qty: quantity,
                    );
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}
