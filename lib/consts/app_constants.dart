import 'package:flutter/material.dart';
import 'package:wearme/models/categories_model.dart';

class AppConstants {
  static const List<String> bannersImages = [
    'assets/user/banners/banner_1.png',
    'assets/user/banners/banner_2.png',
  ];

  static final List<CategoriesModel> categoriesList = [
    CategoriesModel(
      id: 'women',
      name: 'Women',
      icon: Icons.woman,
    ),
    CategoriesModel(
      id: 'men',
      name: 'Men',
      icon: Icons.man,
    ),
    CategoriesModel(
      id: 'accessories',
      name: 'Accessories',
      icon: Icons.watch,
    ),
  ];

  static const List<String> sizesList = ['XS', 'S', 'M', 'L', 'XL'];
  static const List<String> brandsList = [
    'Zara',
    'H&M',
    'Nike',
    'Adidas',
    'Local brand',
  ];
  static const List<String> productCategories = ['Women', 'Men', 'Accessories'];
  static const String paymentApiUrl = 'https://example.invalid/payments';
  static const bool useMockPayment = true;
}
