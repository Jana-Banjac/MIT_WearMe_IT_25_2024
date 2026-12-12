import 'package:flutter/foundation.dart';
import 'package:wearme/models/product_model.dart';

class ProductsProvider extends ChangeNotifier {
  // TEMPORARY sample data – replaced by Cloud Firestore in part 3.
  final Map<String, ProductModel> _products = {
    for (final product in _sampleProducts) product.productId: product,
  };

  Map<String, ProductModel> get getProducts => _products;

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
}

final List<ProductModel> _sampleProducts = [
  _product('women-1', 'Elegant Linen Dress', 'Women', 'Zara', 'Linen', 8990),
  _product(
    'women-2',
    'Classic Beige Blazer',
    'Women',
    'H&M',
    'Cotton blend',
    12490,
  ),
  _product(
    'women-3',
    'Summer Floral Skirt',
    'Women',
    'Local brand',
    'Viscose',
    4990,
  ),
  _product('men-1', 'Oxford Cotton Shirt', 'Men', 'Zara', 'Cotton', 6990),
  _product('men-2', 'Urban Denim Jacket', 'Men', 'H&M', 'Denim', 14990),
  _product(
    'men-3',
    'Relaxed Jogger Pants',
    'Men',
    'Nike',
    'Cotton blend',
    7990,
  ),
  _product(
    'acc-1',
    'Leather Crossbody Bag',
    'Accessories',
    'Local brand',
    'Leather',
    5990,
  ),
  _product(
    'acc-2',
    'Classic Aviator Sunglasses',
    'Accessories',
    'Zara',
    'Metal',
    3990,
  ),
  _product(
    'acc-3',
    'Essential Cotton Cap',
    'Accessories',
    'Adidas',
    'Cotton',
    2990,
  ),
];

ProductModel _product(
  String id,
  String title,
  String category,
  String brand,
  String material,
  double price,
) {
  return ProductModel(
    productId: id,
    productTitle: title,
    productCategory: category,
    productBrand: brand,
    productMaterial: material,
    productDescription: 'A comfortable and stylish $title for everyday wear.',
    productPrice: price,
    productQuantity: 25,
    productSizes: const ['XS', 'S', 'M', 'L', 'XL'],
    productImages: [
      'https://images.unsplash.com/photo-1445205170230-053b83016050'
          '?auto=format&fit=crop&w=900&q=80',
      'https://images.unsplash.com/photo-1490481651871-ab68de25d43d'
          '?auto=format&fit=crop&w=900&q=80',
    ],
  );
}
