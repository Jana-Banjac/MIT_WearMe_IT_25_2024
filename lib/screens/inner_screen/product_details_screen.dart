import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/product_model.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/products/heart_btn.dart';
import 'package:wearme/widgets/subtitle_text.dart';
import 'package:wearme/widgets/title_text.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  static const routeName = '/ProductDetailsScreen';

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String? _selectedSize;

  @override
  Widget build(BuildContext context) {
    final productsProvider = context.watch<ProductsProvider>();
    if (productsProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (productsProvider.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product details')),
        body: Center(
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
        ),
      );
    }
    final productId = ModalRoute.of(context)?.settings.arguments;
    final product = productId is String
        ? productsProvider.findByProductId(productId)
        : null;
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product details')),
        body: const Center(child: Text('Product not found')),
      );
    }

    final cartProvider = context.watch<CartProvider>();
    final inCart = _selectedSize != null &&
        cartProvider.isProdinCart(
          productId: product.productId,
          size: _selectedSize!,
        );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: [
          HeartButtonWidget(productId: product.productId),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SizedBox(
            height: 340,
            child: product.productImages.isEmpty
                ? const Center(child: Icon(Icons.image_not_supported, size: 72))
                : Swiper(
                    itemCount: product.productImages.length,
                    pagination: const SwiperPagination(
                      builder: SwiperPagination.dots,
                    ),
                    itemBuilder: (context, index) => FancyShimmerImage(
                      imageUrl: product.productImages[index],
                      width: double.infinity,
                      boxFit: BoxFit.cover,
                      errorWidget: const Center(
                        child: Icon(Icons.image_not_supported, size: 72),
                      ),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitlesTextWidget(label: product.productTitle, fontSize: 24),
                const SizedBox(height: 4),
                SubtitleTextWidget(
                  label: product.productBrand,
                  color: Colors.grey.shade700,
                ),
                const SizedBox(height: 8),
                TitlesTextWidget(
                  label: '${product.productPrice.toStringAsFixed(0)} RSD',
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text('Material: ${product.productMaterial}'),
                const SizedBox(height: 4),
                Text(
                  product.productQuantity > 0
                      ? 'In stock: ${product.productQuantity}'
                      : 'Out of stock',
                  style: TextStyle(
                    color: product.productQuantity > 0
                        ? Colors.green.shade700
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Size',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final size in product.productSizes)
                      ChoiceChip(
                        label: Text(size),
                        selected: _selectedSize == size,
                        onSelected: (selected) => setState(
                          () => _selectedSize = selected ? size : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Category: ${product.productCategory}'),
                const SizedBox(height: 8),
                const Text(
                  'Description',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(product.productDescription),
                const SizedBox(height: 24),
                // Reviews – added in part 4
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: product.productQuantity == 0 || _selectedSize == null
              ? null
              : () => _addToCart(product, inCart),
          icon: Icon(inCart ? Icons.check : Icons.add_shopping_cart),
          label: Text(inCart ? 'In cart' : 'Add to cart'),
        ),
      ),
    );
  }

  void _addToCart(ProductModel product, bool inCart) {
    if (!MyAppFunctions.requireLogin(context: context)) return;
    if (inCart) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('In cart')),
      );
      return;
    }
    context.read<CartProvider>().addProductToCart(
          productId: product.productId,
          size: _selectedSize!,
          stock: product.productQuantity,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to cart')),
    );
  }
}
