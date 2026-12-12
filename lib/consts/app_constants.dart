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
      image: 'assets/user/categories/women.png',
    ),
    CategoriesModel(
      id: 'men',
      name: 'Men',
      image: 'assets/user/categories/men.png',
    ),
    CategoriesModel(
      id: 'accessories',
      name: 'Accessories',
      image: 'assets/user/categories/accessories.png',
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
}
