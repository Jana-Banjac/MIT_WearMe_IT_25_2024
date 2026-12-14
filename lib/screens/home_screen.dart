import 'dart:math';

import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/app_constants.dart';
import 'package:wearme/models/product_model.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/services/assets_manager.dart';
import 'package:wearme/widgets/products/ctg_rounded_widget.dart';
import 'package:wearme/widgets/products/latest_arrival.dart';
import 'package:wearme/widgets/title_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const routeName = '/HomeScreen';

  @override
  Widget build(BuildContext context) {
    final productsProvider = context.watch<ProductsProvider>();
    final products = productsProvider.getProducts.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              AssetsManager.logo,
              height: 34,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.shopping_bag_outlined, size: 30),
            ),
            const SizedBox(width: 8),
            const Text('WearMe'),
          ],
        ),
      ),
      body: _productsBody(context, productsProvider, products),
    );
  }

  Widget _productsBody(
    BuildContext context,
    ProductsProvider productsProvider,
    List<ProductModel> products,
  ) {
    if (productsProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (productsProvider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Unable to load products: ${productsProvider.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: productsProvider.retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (products.isEmpty) {
      return const Center(child: Text('No products found'));
    }
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 180,
            child: Swiper(
              autoplay: true,
              itemCount: AppConstants.bannersImages.length,
              pagination: const SwiperPagination(
                builder: SwiperPagination.dots,
              ),
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    AppConstants.bannersImages[index],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: const Icon(Icons.storefront, size: 72),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: TitlesTextWidget(label: 'Latest arrival'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 260,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: min(10, products.length),
              itemBuilder: (context, index) => ChangeNotifierProvider.value(
                value: products[index],
                child: const LatestArrivalWidget(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: TitlesTextWidget(label: 'Categories'),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.85,
              ),
              itemCount: AppConstants.categoriesList.length,
              itemBuilder: (context, index) => CategoryRoundedWidget(
                category: AppConstants.categoriesList[index],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
