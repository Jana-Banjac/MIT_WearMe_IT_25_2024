import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/order_model.dart';
import 'package:wearme/providers/admin_orders_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/admin/dashboard_btn.dart';
import 'package:wearme/widgets/admin/status_chip.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  static const routeName = '/AdminOrdersScreen';

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) => AdminAccessGuard(
        child: Scaffold(
          appBar: AppBar(title: const Text('Manage orders')),
          body: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      selected: _filter == null,
                      onSelected: () => setState(() => _filter = null),
                    ),
                    ...OrderStatus.values.map(
                      (status) => _FilterChip(
                        label: status.label,
                        selected: _filter == status,
                        onSelected: () => setState(() => _filter = status),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<OrderModel>>(
                  stream: context
                      .read<AdminOrdersProvider>()
                      .ordersStreamFor(_filter),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text('Unable to load orders: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final orders = snapshot.data!;
                    if (orders.isEmpty) {
                      return const Center(child: Text('No orders found.'));
                    }
                    return ListView.separated(
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return ListTile(
                          title: Text(order.userName.isEmpty
                              ? 'Order ${order.orderId}'
                              : order.userName),
                          subtitle: Text(
                            '${order.orderId}\n${_formatDate(order.createdAt)} · '
                            '${order.total.toStringAsFixed(2)} RSD',
                          ),
                          isThreeLine: true,
                          trailing: StatusChipWidget(order.status),
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => _OrderDetailsSheet(order: order),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );

  String _formatDate(Timestamp timestamp) =>
      timestamp.toDate().toLocal().toString().split('.').first;
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onSelected(),
        ),
      );
}

class _OrderDetailsSheet extends StatefulWidget {
  const _OrderDetailsSheet({required this.order});

  final OrderModel order;

  @override
  State<_OrderDetailsSheet> createState() => _OrderDetailsSheetState();
}

class _OrderDetailsSheetState extends State<_OrderDetailsSheet> {
  bool _isUpdating = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final isFinal = order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.delivered;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Order ${order.orderId}',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('${order.userName} · ${order.createdAt.toDate()}'),
              Text('Total: ${order.total.toStringAsFixed(2)} RSD'),
              const SizedBox(height: 12),
              const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
              ...order.items.map(
                (item) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${item.title} (${item.size})'),
                  subtitle: Text(
                    '${item.quantity} × ${item.price.toStringAsFixed(2)} RSD',
                  ),
                ),
              ),
              const Divider(),
              Text('Delivery address: ${order.address}'),
              const SizedBox(height: 6),
              Text(
                'Payment: ${order.paymentBrand} •••• ${order.paymentLast4} '
                '(${order.paymentStatus})',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Status: '),
                  StatusChipWidget(order.status),
                ],
              ),
              if (!isFinal) ...[
                const SizedBox(height: 8),
                const Text('Change status'),
                Wrap(
                  spacing: 8,
                  children: OrderStatus.values
                      .where(
                        (status) =>
                            status != OrderStatus.pending &&
                            status != order.status,
                      )
                      .map(
                        (status) => OutlinedButton(
                          onPressed:
                              _isUpdating ? null : () => _changeStatus(status),
                          child: Text('Mark as ${status.label.toLowerCase()}'),
                        ),
                      )
                      .toList(),
                ),
              ],
              if (_isUpdating)
                const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _changeStatus(OrderStatus status) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm order status'),
        content: Text('Mark this order as ${status.label.toLowerCase()}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isUpdating = true);
    try {
      await context
          .read<AdminOrdersProvider>()
          .updateStatus(widget.order.orderId, status);
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.message ?? error.code,
        fct: () {},
      );
    } catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: 'Unable to update order: $error',
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }
}
