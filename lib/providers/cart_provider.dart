import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:wearme/models/cart_model.dart';
import 'package:wearme/providers/products_provider.dart';

class CartProvider extends ChangeNotifier {
  CartProvider({ProductsProvider? productsProvider})
      : _productsProvider = productsProvider;

  final Map<String, CartModel> _cartItems = {};
  final Map<String, int> _productStocks = {};
  final ProductsProvider? _productsProvider;
  Future<void> _writeQueue = Future<void>.value();
  String? _loadedUserId;
  String? _error;

  Map<String, CartModel> get getCartitems => Map.unmodifiable(_cartItems);
  String? get error => _error;

  Future<void> fetchCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      clearLocalCart(persist: false);
      return;
    }
    if (_loadedUserId != user.uid) {
      _cartItems.clear();
      _productStocks.clear();
      _loadedUserId = user.uid;
      notifyListeners();
    }
    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (FirebaseAuth.instance.currentUser?.uid != user.uid) return;
      final rawItems = document.data()?['userCart'];
      _cartItems.clear();
      _productStocks.clear();
      if (rawItems is List) {
        for (final rawItem in rawItems.whereType<Map>()) {
          final item = Map<String, dynamic>.from(rawItem);
          final productId = item['productId'] as String?;
          final size = item['size'] as String?;
          final quantity = (item['quantity'] as num?)?.toInt();
          if (productId == null ||
              size == null ||
              quantity == null ||
              quantity < 1) {
            continue;
          }
          final cartId = item['cartId'] as String? ?? '$productId|$size';
          _cartItems[cartId] = CartModel(
            cartId: cartId,
            productId: productId,
            size: size,
            quantity: quantity,
          );
        }
      }
      _error = null;
      notifyListeners();
    } on FirebaseException catch (error) {
      _error = error.message ?? error.code;
      notifyListeners();
      rethrow;
    }
  }

  void addProductToCart({
    required String productId,
    required String size,
    int? stock,
  }) {
    final cartKey = '$productId|$size';
    final current = _cartItems[cartKey];
    final availableStock = stock ??
        _productsProvider?.findByProductId(productId)?.productQuantity ??
        1;
    if (availableStock < 1) return;
    final maxStock = availableStock;
    _productStocks[cartKey] = maxStock;
    _cartItems[cartKey] = CartModel(
      cartId: cartKey,
      productId: productId,
      size: size,
      quantity: current == null
          ? 1
          : (current.quantity + 1).clamp(1, maxStock).toInt(),
    );
    notifyListeners();
    unawaited(_persistCart());
  }

  bool isProdinCart({required String productId, required String size}) =>
      _cartItems.containsKey('$productId|$size');

  void updateQty({required String cartKey, required int qty}) {
    final item = _cartItems[cartKey];
    if (item == null) return;
    final stock = _productStocks[cartKey] ??
        _productsProvider?.findByProductId(item.productId)?.productQuantity ??
        1;
    _cartItems[cartKey] = CartModel(
      cartId: item.cartId,
      productId: item.productId,
      size: item.size,
      quantity: qty.clamp(1, stock).toInt(),
    );
    notifyListeners();
    unawaited(_persistCart());
  }

  void removeOneItem(String cartKey) {
    _cartItems.remove(cartKey);
    _productStocks.remove(cartKey);
    notifyListeners();
    unawaited(_persistCart());
  }

  void clearLocalCart({bool persist = true}) {
    _cartItems.clear();
    _productStocks.clear();
    if (FirebaseAuth.instance.currentUser == null) _loadedUserId = null;
    notifyListeners();
    if (persist) unawaited(_persistCart());
  }

  Future<void> clearCart() async {
    _cartItems.clear();
    _productStocks.clear();
    notifyListeners();
    await _persistCart();
  }

  Future<void> _persistCart() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Future<void>.value();
    final serializedItems = _cartItems.values
        .map(
          (item) => {
            'cartId': item.cartId,
            'productId': item.productId,
            'size': item.size,
            'quantity': item.quantity,
          },
        )
        .toList(growable: false);
    _writeQueue = _writeQueue.then((_) async {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
          {'userCart': serializedItems},
          SetOptions(merge: true),
        );
        _error = null;
      } on FirebaseException catch (error) {
        _error = error.message ?? error.code;
      } finally {
        notifyListeners();
      }
    });
    return _writeQueue;
  }

  double getTotal({required ProductsProvider productsProvider}) {
    return _cartItems.values.fold<double>(0, (total, item) {
      final product = productsProvider.findByProductId(item.productId);
      return total + (product?.productPrice ?? 0) * item.quantity;
    });
  }

  int getQty() =>
      _cartItems.values.fold(0, (total, item) => total + item.quantity);
}
