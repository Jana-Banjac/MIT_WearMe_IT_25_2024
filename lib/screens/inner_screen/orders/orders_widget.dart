import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/order_model.dart';
import 'package:wearme/providers/orders_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/products/product_image.dart';

class OrderWidget extends StatefulWidget {
  const OrderWidget({super.key, required this.order});

  final OrderModel order;

  @override
  State<OrderWidget> createState() => _OrderWidgetState();
}

class _OrderWidgetState extends State<OrderWidget> {
  bool _isCancelling = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final shortId = order.orderId.length > 8
        ? order.orderId.substring(0, 8)
        : order.orderId;
    return Card(
      child: ExpansionTile(
        title: Text('Order $shortId'),
        subtitle: Text(
          '${DateFormat('d MMM yyyy').format(order.createdAt.toDate())} - '
          '${order.items.length} item(s)',
        ),
        trailing: Chip(
          label: Text(order.status.label),
          backgroundColor: order.status.color.withOpacity(0.15),
          labelStyle: TextStyle(
            color: order.status.color,
            fontWeight: FontWeight.w600,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final item in order.items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SizedBox(
                width: 48,
                height: 56,
                child: ProductImageWidget(
                  url: item.image,
                  width: 48,
                  height: 56,
                ),
              ),
              title: Text(item.title),
              subtitle: Text(
                'Size ${item.size} - Qty ${item.quantity} - '
                '${item.price.toStringAsFixed(0)} RSD each',
              ),
            ),
          const Divider(),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Delivery: ${order.address}'),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Payment: ${order.paymentBrand} ending ${order.paymentLast4}',
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Total: ${order.total.toStringAsFixed(0)} RSD',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (order.status == OrderStatus.pending)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isCancelling ? null : _cancelOrder,
                child: _isCancelling
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Cancel order'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel order?'),
        content: const Text('This pending order will be cancelled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep order'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isCancelling = true);
    try {
      await context.read<OrdersProvider>().cancelOrder(widget.order.orderId);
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
        subtitle: error.toString(),
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }
}
