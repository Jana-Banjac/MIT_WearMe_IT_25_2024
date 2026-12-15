import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:wearme/models/product_model.dart';

class ProductsProvider extends ChangeNotifier {
  final Map<String, ProductModel> _products = {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _productsSubscription;
  bool _isLoading = true;
  String? _error;

  Map<String, ProductModel> get getProducts => Map.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get error => _error;

  ProductModel? findByProductId(String productId) => _products[productId];

  List<ProductModel> findByCategory(String category) => _products.values
      .where((product) => product.productCategory == category)
      .toList();

  List<ProductModel> searchQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return _products.values.toList();
    return _products.values
        .where(
          (product) =>
              product.productTitle.toLowerCase().contains(normalized) ||
              product.productBrand.toLowerCase().contains(normalized) ||
              product.productCategory.toLowerCase().contains(normalized),
        )
        .toList();
  }

  double get minPrice {
    if (_products.isEmpty) return 0;
    return _products.values
        .map((product) => product.productPrice)
        .reduce((first, second) => first < second ? first : second);
  }

  double get maxPrice {
    if (_products.isEmpty) return 0;
    return _products.values
        .map((product) => product.productPrice)
        .reduce((first, second) => first > second ? first : second);
  }

  List<ProductModel> filterProducts({
    String? category,
    String? size,
    String? brand,
    RangeValues? priceRange,
    required String searchText,
  }) {
    final normalizedSearch = searchText.trim().toLowerCase();
    return _products.values.where((product) {
      final matchesSearch = normalizedSearch.isEmpty ||
          product.productTitle.toLowerCase().contains(normalizedSearch) ||
          product.productBrand.toLowerCase().contains(normalizedSearch) ||
          product.productCategory.toLowerCase().contains(normalizedSearch);
      final matchesCategory =
          category == null || product.productCategory == category;
      final matchesSize = size == null || product.productSizes.contains(size);
      final matchesBrand = brand == null || product.productBrand == brand;
      final matchesPrice = priceRange == null ||
          (product.productPrice >= priceRange.start &&
              product.productPrice <= priceRange.end);
      return matchesSearch &&
          matchesCategory &&
          matchesSize &&
          matchesBrand &&
          matchesPrice;
    }).toList();
  }

  void listenToProducts() {
    _productsSubscription?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _productsSubscription = FirebaseFirestore.instance
          .collection('products')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen(
        (snapshot) {
          _products
            ..clear()
            ..addEntries(
              snapshot.docs.map((document) {
                final product = ProductModel.fromDoc(document);
                return MapEntry(product.productId, product);
              }),
            );
          _isLoading = false;
          _error = null;
          notifyListeners();
        },
        onError: (Object error) {
          _isLoading = false;
          _error = error is FirebaseException
              ? error.message ?? error.code
              : error.toString();
          notifyListeners();
        },
      );
    } on FirebaseException catch (error) {
      _isLoading = false;
      _error = error.message ?? error.code;
      notifyListeners();
    } catch (error) {
      _isLoading = false;
      _error = error.toString();
      notifyListeners();
    }
  }

  void retry() => listenToProducts();

  Future<String> addProduct({required ProductModel data}) async {
    final reference = FirebaseFirestore.instance.collection('products').doc();
    final product = ProductModel(
      productId: reference.id,
      productTitle: data.productTitle,
      productCategory: data.productCategory,
      productBrand: data.productBrand,
      productMaterial: data.productMaterial,
      productDescription: data.productDescription,
      productPrice: data.productPrice,
      productQuantity: data.productQuantity,
      productSizes: data.productSizes,
      productImages: data.productImages,
      createdAt: Timestamp.now(),
    );
    await reference.set(product.toMap());
    return reference.id;
  }

  Future<void> updateProduct({required ProductModel data}) async {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(data.productId)
        .update(data.toMap());
  }

  Future<void> deleteProduct(String productId) async {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(productId)
        .delete();
  }

  @override
  void dispose() {
    _productsSubscription?.cancel();
    super.dispose();
  }
}
