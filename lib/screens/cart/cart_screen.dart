import 'package:flutter/material.dart';
import 'package:wearme/widgets/empty_bag.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const routeName = '/CartScreen';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyBagWidget(
        imagePath: 'assets/user/bag/bag.png',
        title: 'Your cart is empty',
        subtitle: 'Add products to your cart',
        buttonText: 'Shop now',
      ),
    );
  }
}
