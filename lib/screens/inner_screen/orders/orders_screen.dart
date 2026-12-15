import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/order_model.dart';
import 'package:wearme/providers/orders_provider.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/empty_bag.dart';

import 'orders_widget.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  static const routeName = '/OrdersScreen';

  @override
  Widget build(BuildContext context) {
    if (!context.watch<UserProvider>().isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Placed orders')),
        body: Center(
          child: FilledButton(
            onPressed: () => MyAppFunctions.requireLogin(context: context),
            child: const Text('Login to view orders'),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Placed orders')),
      body: StreamBuilder<List<OrderModel>>(
        stream: context.read<OrdersProvider>().ordersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Unable to load orders: ${snapshot.error}'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data!;
          if (orders.isEmpty) {
            return const EmptyBagWidget(
              icon: Icons.receipt_long_outlined,
              title: 'No orders have been placed yet',
              subtitle: 'Your orders will appear here',
              buttonText: 'Start shopping',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) => OrderWidget(order: orders[index]),
          );
        },
      ),
    );
  }
}
