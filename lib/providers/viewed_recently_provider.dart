import 'package:flutter/foundation.dart';
import 'package:wearme/models/viewed_products.dart';

class ViewedRecentlyProvider extends ChangeNotifier {
  final Map<String, ViewedProdModel> _viewedProducts = {};

  Map<String, ViewedProdModel> get getViewedProducts =>
      Map.unmodifiable(_viewedProducts);

  void addOrRemoveFromViewedProd({required String productId}) {
    _viewedProducts.remove(productId);
    _viewedProducts[productId] =
        ViewedProdModel(viewedProdId: productId, productId: productId);
    notifyListeners();
  }

  void clearViewed() {
    _viewedProducts.clear();
    notifyListeners();
  }
}
