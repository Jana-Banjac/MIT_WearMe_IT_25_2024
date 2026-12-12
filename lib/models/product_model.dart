import 'package:flutter/foundation.dart';

class ProductModel extends ChangeNotifier {
  ProductModel({
    required this.productId,
    required this.productTitle,
    required this.productCategory,
    required this.productBrand,
    required this.productMaterial,
    required this.productDescription,
    required this.productPrice,
    required this.productQuantity,
    required this.productSizes,
    required this.productImages,
  });

  final String productId;
  final String productTitle;
  final String productCategory;
  final String productBrand;
  final String productMaterial;
  final String productDescription;
  final double productPrice;
  final int productQuantity;
  final List<String> productSizes;
  final List<String> productImages;

  String get productImage =>
      productImages.isNotEmpty ? productImages.first : '';
}
