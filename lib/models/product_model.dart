import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
    this.createdAt,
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
  final Timestamp? createdAt;

  String get productImage =>
      productImages.isNotEmpty ? productImages.first : '';

  factory ProductModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};
    return ProductModel(
      productId: data['productId'] as String? ?? document.id,
      productTitle: data['productTitle'] as String? ?? '',
      productCategory: data['productCategory'] as String? ?? '',
      productBrand: data['productBrand'] as String? ?? '',
      productMaterial: data['productMaterial'] as String? ?? '',
      productDescription: data['productDescription'] as String? ?? '',
      productPrice: (data['productPrice'] as num?)?.toDouble() ?? 0,
      productQuantity: (data['productQuantity'] as num?)?.toInt() ?? 0,
      productSizes: _stringList(data['productSizes']),
      productImages: _stringList(data['productImages']),
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productTitle': productTitle,
        'productPrice': productPrice,
        'productCategory': productCategory,
        'productBrand': productBrand,
        'productMaterial': productMaterial,
        'productSizes': productSizes,
        'productDescription': productDescription,
        'productImages': productImages,
        'productQuantity': productQuantity,
        'createdAt': createdAt ?? Timestamp.now(),
      };
}

List<String> _stringList(Object? value) =>
    value is List ? value.whereType<String>().toList() : <String>[];
