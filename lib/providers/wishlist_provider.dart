import 'package:flutter/foundation.dart';
import 'package:wearme/models/wishlist_model.dart';

class WishlistProvider extends ChangeNotifier {
  final Map<String, WishlistModel> _wishlistItems = {};

  Map<String, WishlistModel> get getWishlists =>
      Map.unmodifiable(_wishlistItems);

  void addOrRemoveFromWishlist({required String productId}) {
    if (_wishlistItems.containsKey(productId)) {
      _wishlistItems.remove(productId);
    } else {
      _wishlistItems[productId] =
          WishlistModel(wishlistId: productId, productId: productId);
    }
    notifyListeners();
  }

  bool isProdinWishlist({required String productId}) =>
      _wishlistItems.containsKey(productId);

  void clearLocalWishlist() {
    _wishlistItems.clear();
    notifyListeners();
  }
}
