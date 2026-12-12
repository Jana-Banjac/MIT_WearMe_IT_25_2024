class CartModel {
  CartModel({
    required this.cartId,
    required this.productId,
    required this.size,
    required this.quantity,
  });

  final String cartId;
  final String productId;
  final String size;
  final int quantity;
}
