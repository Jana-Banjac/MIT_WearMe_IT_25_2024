import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/product_model.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/viewed_recently_provider.dart';
import 'package:wearme/screens/inner_screen/product_details_screen.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/products/heart_btn.dart';

class ProductWidget extends StatelessWidget {
  const ProductWidget({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                InkWell(
                  onTap: () => _openDetails(context),
                  child: FancyShimmerImage(
                    imageUrl: product.productImage,
                    boxFit: BoxFit.cover,
                    errorWidget: const Icon(Icons.image_not_supported),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: HeartButtonWidget(
                    productId: product.productId,
                    bkgColor: Theme.of(context).colorScheme.surface,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
            child: InkWell(
              onTap: () => _openDetails(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    product.productBrand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text('${product.productPrice.toStringAsFixed(0)} RSD'),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Add to cart',
              onPressed:
                  product.productQuantity == 0 || product.productSizes.isEmpty
                      ? null
                      : () {
                          if (!MyAppFunctions.requireLogin(
                            context: context,
                          )) {
                            return;
                          }
                          context.read<CartProvider>().addProductToCart(
                                productId: product.productId,
                                size: product.productSizes.first,
                                stock: product.productQuantity,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('${product.productTitle} added to cart'),
                            ),
                          );
                        },
              icon: const Icon(Icons.add_shopping_cart),
            ),
          ),
        ],
      ),
    );
  }

  void _openDetails(BuildContext context) {
    context.read<ViewedRecentlyProvider>().addOrRemoveFromViewedProd(
          productId: product.productId,
        );
    Navigator.pushNamed(
      context,
      ProductDetailsScreen.routeName,
      arguments: product.productId,
    );
  }
}
