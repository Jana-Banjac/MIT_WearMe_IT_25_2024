import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/order_model.dart';
import 'package:wearme/providers/admin_orders_provider.dart';
import 'package:wearme/providers/admin_users_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/screens/admin/admin_orders_screen.dart';
import 'package:wearme/screens/admin/admin_posts_screen.dart';
import 'package:wearme/screens/admin/admin_products_screen.dart';
import 'package:wearme/screens/admin/admin_users_screen.dart';
import 'package:wearme/widgets/admin/dashboard_btn.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const routeName = '/AdminDashboardScreen';

  @override
  Widget build(BuildContext context) => AdminAccessGuard(
        child: Scaffold(
          appBar: AppBar(title: const Text('Admin panel')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Counters(),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: MediaQuery.sizeOf(context).width > 650 ? 3 : 2,
                childAspectRatio: 1.25,
                children: [
                  DashboardButtonWidget(
                    text: 'Products',
                    icon: Icons.inventory_2_outlined,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AdminProductsScreen.routeName,
                    ),
                  ),
                  DashboardButtonWidget(
                    text: 'Orders',
                    icon: Icons.receipt_long_outlined,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AdminOrdersScreen.routeName,
                    ),
                  ),
                  DashboardButtonWidget(
                    text: 'Users',
                    icon: Icons.people_outline,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AdminUsersScreen.routeName,
                    ),
                  ),
                  DashboardButtonWidget(
                    text: 'Posts & comments',
                    icon: Icons.forum_outlined,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AdminPostsScreen.routeName,
                    ),
                  ),
                  DashboardButtonWidget(
                    text: 'Reviews',
                    icon: Icons.star_outline,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AdminPostsScreen.routeName,
                      arguments: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _Counters extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final productsCount = context.watch<ProductsProvider>().getProducts.length;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _CounterCard(label: 'Products', value: '$productsCount'),
        StreamBuilder<List<OrderModel>>(
          stream: context
              .read<AdminOrdersProvider>()
              .ordersStreamFor(OrderStatus.pending),
          builder: (context, snapshot) => _CounterCard(
            label: 'Pending orders',
            value: snapshot.hasData ? '${snapshot.data!.length}' : '…',
          ),
        ),
        StreamBuilder(
          stream: context.read<AdminUsersProvider>().usersStream,
          builder: (context, snapshot) => _CounterCard(
            label: 'Users',
            value: snapshot.hasData ? '${snapshot.data!.length}' : '…',
          ),
        ),
      ],
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 155,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.headlineSmall),
              ],
            ),
          ),
        ),
      );
}
