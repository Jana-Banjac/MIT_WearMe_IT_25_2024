import 'package:flutter/material.dart';
import 'package:wearme/widgets/empty_bag.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  static const routeName = '/OrdersScreen';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Placed orders')),
      body: const EmptyBagWidget(
        imagePath: 'assets/user/bag/bag.png',
        title: 'No orders have been placed yet',
        subtitle: 'Your orders will appear here',
        buttonText: 'Start shopping',
      ),
    );
  }
}
