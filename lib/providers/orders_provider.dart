import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:wearme/models/cart_model.dart';
import 'package:wearme/models/order_model.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/services/payment_service.dart';

class OrdersProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<OrderModel>> get ordersStream {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream<List<OrderModel>>.value(const []);
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(OrderModel.fromDoc).toList(growable: false),
        );
  }

  Future<String> placeOrder({
    required List<CartModel> cartItems,
    required ProductsProvider productsProvider,
    required String address,
    required PaymentResult paymentResult,
    required String cardBrand,
    required String cardLast4,
    String? orderId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to place an order.');
    }
    if (!paymentResult.success) {
      throw StateError(paymentResult.message ?? 'Payment was not approved.');
    }
    if (cartItems.isEmpty) throw StateError('Your cart is empty.');
    if (cartItems.any((item) => item.quantity < 1 || item.productId.isEmpty)) {
      throw StateError('Your cart contains an invalid item.');
    }

    final userRef = _firestore.collection('users').doc(user.uid);
    final userSnapshot = await userRef.get();
    final userName =
        userSnapshot.data()?['userName'] as String? ?? user.displayName ?? '';
    final orderRef = orderId == null
        ? _firestore.collection('orders').doc()
        : _firestore.collection('orders').doc(orderId);

    await _firestore.runTransaction((transaction) async {
      final quantities = <String, int>{};
      for (final item in cartItems) {
        quantities.update(
          item.productId,
          (quantity) => quantity + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }

      final productSnapshots =
          <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final productId in quantities.keys) {
        final productRef = _firestore.collection('products').doc(productId);
        productSnapshots[productId] = await transaction.get(productRef);
      }

      for (final entry in quantities.entries) {
        final snapshot = productSnapshots[entry.key]!;
        final stock =
            (snapshot.data()?['productQuantity'] as num?)?.toInt() ?? 0;
        if (!snapshot.exists || stock < entry.value) {
          throw StateError(
            'Insufficient stock for ${entry.key}. Please update your cart.',
          );
        }
      }

      final items = <OrderItem>[];
      var total = 0.0;
      for (final item in cartItems) {
        final data = productSnapshots[item.productId]!.data()!;
        final price = (data['productPrice'] as num?)?.toDouble() ?? 0;
        final quantity = item.quantity;
        final rawImages = data['productImages'];
        final image = rawImages is List &&
                rawImages.isNotEmpty &&
                rawImages.first is String
            ? rawImages.first as String
            : '';
        items.add(
          OrderItem(
            productId: item.productId,
            title: data['productTitle'] as String? ?? '',
            image: image,
            price: price,
            size: item.size,
            quantity: quantity,
          ),
        );
        total += price * quantity;
      }

      for (final entry in quantities.entries) {
        final snapshot = productSnapshots[entry.key]!;
        final stock = (snapshot.data()?['productQuantity'] as num).toInt();
        transaction.update(snapshot.reference, {
          'productQuantity': stock - entry.value,
        });
      }

      final order = OrderModel(
        orderId: orderRef.id,
        userId: user.uid,
        userName: userName,
        items: items,
        total: total,
        status: OrderStatus.pending,
        paymentStatus: 'paid',
        paymentLast4: cardLast4,
        paymentBrand: cardBrand,
        address: address.trim(),
        createdAt: Timestamp.now(),
      );
      transaction.set(orderRef, order.toMap());
      transaction.update(userRef, {'userCart': <Map<String, dynamic>>[]});
    });
    notifyListeners();
    return orderRef.id;
  }

  Future<void> cancelOrder(String orderId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to cancel an order.');
    }
    final orderRef = _firestore.collection('orders').doc(orderId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(orderRef);
      if (!snapshot.exists) throw StateError('Order not found.');
      final order = OrderModel.fromDoc(snapshot);
      if (order.userId != user.uid) {
        throw StateError('You cannot cancel another user\'s order.');
      }
      if (order.status != OrderStatus.pending) {
        throw StateError('Only pending orders can be cancelled.');
      }

      final quantities = <String, int>{};
      for (final item in order.items) {
        quantities.update(
          item.productId,
          (quantity) => quantity + item.quantity,
          ifAbsent: () => item.quantity,
        );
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
          final stock =
              (product.data()?['productQuantity'] as num?)?.toInt() ?? 0;
          transaction.update(product.reference, {
            'productQuantity': stock + entry.value,
          });
        }
      }
      transaction.update(orderRef, {'status': OrderStatus.cancelled.name});
    });
    notifyListeners();
  }
}
