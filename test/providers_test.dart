import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/providers/viewed_recently_provider.dart';
import 'package:wearme/providers/wishlist_provider.dart';

void main() {
  test('product filters combine search, category, size, brand and price', () {
    final products = ProductsProvider();
    final result = products.filterProducts(
      searchText: 'elegant',
      category: 'Women',
      size: 'M',
      brand: 'Zara',
      priceRange: const RangeValues(5000, 10000),
    );

    expect(result.map((product) => product.productId), ['women-1']);
    expect(products.minPrice, 2990);
    expect(products.maxPrice, 14990);
  });

  test('cart separates sizes and clamps quantity to product stock', () {
    final products = ProductsProvider();
    final cart = CartProvider(productsProvider: products);

    cart.addProductToCart(productId: 'women-1', size: 'S');
    cart.addProductToCart(productId: 'women-1', size: 'S');
    cart.addProductToCart(productId: 'women-1', size: 'M');
    cart.addProductToCart(
      productId: 'women-1',
      size: 'XL',
      stock: 0,
    );
    cart.updateQty(cartKey: 'women-1|S', qty: 100);

    expect(cart.getCartitems.length, 2);
    expect(cart.getCartitems['women-1|S']?.quantity, 25);
    expect(cart.getQty(), 26);
    expect(cart.getTotal(productsProvider: products), 26 * 8990);

    cart.removeOneItem('women-1|M');
    expect(cart.getCartitems.containsKey('women-1|M'), isFalse);
    cart.clearLocalCart();
    expect(cart.getQty(), 0);
  });

  test('wishlist toggles and recently viewed reorders duplicates', () {
    final wishlist = WishlistProvider();
    wishlist.addOrRemoveFromWishlist(productId: 'women-1');
    expect(wishlist.isProdinWishlist(productId: 'women-1'), isTrue);
    wishlist.addOrRemoveFromWishlist(productId: 'women-1');
    expect(wishlist.getWishlists, isEmpty);

    final viewed = ViewedRecentlyProvider();
    viewed.addOrRemoveFromViewedProd(productId: 'women-1');
    viewed.addOrRemoveFromViewedProd(productId: 'men-1');
    viewed.addOrRemoveFromViewedProd(productId: 'women-1');
    expect(
      viewed.getViewedProducts.keys.toList(),
      ['men-1', 'women-1'],
    );
    viewed.clearViewed();
    expect(viewed.getViewedProducts, isEmpty);
  });
}
