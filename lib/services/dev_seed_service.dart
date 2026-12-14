// TEMPORARY – to be removed
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:wearme/services/my_app_functions.dart';

class DevSeedService {
  static const _products = [
    _SeedProduct(
      id: 'seed-1',
      title: 'Denim Skirt',
      category: 'Women',
      brand: 'Local brand',
      material: 'Denim',
      sizes: ['XS', 'S', 'M', 'L'],
      price: 3500,
      quantity: 20,
      description: 'A classic denim skirt for everyday outfits.',
      imageUrl:
          'https://raw.githubusercontent.com/Jana-Banjac/MIT_WearMe_IT_25_2024/main/assets/seed/product1.jpg',
    ),
    _SeedProduct(
      id: 'seed-2',
      title: 'Dress',
      category: 'Men',
      brand: 'Local brand',
      material: 'Cotton blend',
      sizes: ['S', 'M', 'L', 'XL'],
      price: 5200,
      quantity: 15,
      description: 'A red patterned dress with a comfortable fit.',
      imageUrl:
          'https://raw.githubusercontent.com/Jana-Banjac/MIT_WearMe_IT_25_2024/main/assets/seed/product2.jpg',
    ),
    _SeedProduct(
      id: 'seed-3',
      title: 'Longsleeve',
      category: 'Accessories',
      brand: 'Local brand',
      material: 'Knit blend',
      sizes: ['M'],
      price: 1800,
      quantity: 30,
      description: 'A cozy long-sleeve knit top for cool days.',
      imageUrl:
          'https://raw.githubusercontent.com/Jana-Banjac/MIT_WearMe_IT_25_2024/main/assets/seed/product3.jpg',
    ),
  ];

  static Future<void> seedProducts({required BuildContext context}) async {
    try {
      for (final product in _products) {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(product.id)
            .set({
          'productId': product.id,
          'productTitle': product.title,
          'productPrice': product.price,
          'productCategory': product.category,
          'productBrand': product.brand,
          'productMaterial': product.material,
          'productSizes': product.sizes,
          'productDescription': product.description,
          'productImages': [product.imageUrl],
          'productQuantity': product.quantity,
          'createdAt': Timestamp.now(),
        });
      }

      await Fluttertoast.showToast(msg: 'Sample products added');
    } on FirebaseException catch (error) {
      if (!context.mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle:
            '${error.toString()}\nCode: ${error.code}\nMessage: ${error.message}',
        fct: () {},
      );
    } catch (error) {
      if (!context.mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.toString(),
        fct: () {},
      );
    }
  }
}

class _SeedProduct {
  const _SeedProduct({
    required this.id,
    required this.title,
    required this.category,
    required this.brand,
    required this.material,
    required this.sizes,
    required this.price,
    required this.quantity,
    required this.description,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String category;
  final String brand;
  final String material;
  final List<String> sizes;
  final int price;
  final int quantity;
  final String description;
  final String imageUrl;
}
