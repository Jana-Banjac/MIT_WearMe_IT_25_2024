import 'package:flutter/foundation.dart';
import 'package:wearme/models/cart_model.dart';
import 'package:wearme/providers/products_provider.dart';

class CartProvider extends ChangeNotifier {
  CartProvider({ProductsProvider? productsProvider})
      : _productsProvider = productsProvider;

  final Map<String, CartModel> _cartItems = {};
  final Map<String, int> _productStocks = {};
  final ProductsProvider? _productsProvider;

  Map<String, CartModel> get getCartitems => Map.unmodifiable(_cartItems);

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
  }

  void removeOneItem(String cartKey) {
    _cartItems.remove(cartKey);
    _productStocks.remove(cartKey);
    notifyListeners();
  }

  void clearLocalCart() {
    _cartItems.clear();
    _productStocks.clear();
    notifyListeners();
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
