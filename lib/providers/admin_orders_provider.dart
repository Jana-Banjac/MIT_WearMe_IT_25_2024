import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:wearme/models/order_model.dart';

class AdminOrdersProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<OrderModel>> get ordersStream => _firestore
      .collection('orders')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(OrderModel.fromDoc).toList(growable: false),
      );

  Stream<List<OrderModel>> ordersStreamFor(OrderStatus? status) {
    final stream = ordersStream;
    if (status == null) return stream;
    return stream.map(
      (orders) =>
          orders.where((order) => order.status == status).toList(growable: false),
    );
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    final orderRef = _firestore.collection('orders').doc(orderId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(orderRef);
      if (!snapshot.exists) throw StateError('Order not found.');
      final order = OrderModel.fromDoc(snapshot);
      if (order.status == status) return;
      if (order.status == OrderStatus.cancelled ||
          order.status == OrderStatus.delivered) {
        throw StateError(
          '${order.status.label} orders cannot be moved to another status.',
        );
      }

      final quantities = <String, int>{};
      if (status == OrderStatus.cancelled) {
        for (final item in order.items) {
          quantities.update(
            item.productId,
            (quantity) => quantity + item.quantity,
            ifAbsent: () => item.quantity,
          );
        }
      }
      final products = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final productId in quantities.keys) {
        products[productId] = await transaction.get(
          _firestore.collection('products').doc(productId),
        );
      }
      for (final entry in quantities.entries) {
        final product = products[entry.key]!;
        if (product.exists) {
          transaction.update(product.reference, {
            'productQuantity': FieldValue.increment(entry.value),
          });
        }
      }
      transaction.update(orderRef, {'status': status.name});
    });
  }
}
