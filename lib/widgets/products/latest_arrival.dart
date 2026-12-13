import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/product_model.dart';
import 'package:wearme/providers/viewed_recently_provider.dart';
import 'package:wearme/screens/inner_screen/product_details_screen.dart';

class LatestArrivalWidget extends StatelessWidget {
  const LatestArrivalWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final product = Provider.of<ProductModel>(context);
    return InkWell(
      onTap: () {
        context.read<ViewedRecentlyProvider>().addOrRemoveFromViewedProd(
              productId: product.productId,
            );
        Navigator.pushNamed(
          context,
          ProductDetailsScreen.routeName,
          arguments: product.productId,
        );
      },
      child: SizedBox(
        width: 170,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FancyShimmerImage(
                  imageUrl: product.productImage,
                  width: double.infinity,
                  boxFit: BoxFit.cover,
                  errorWidget: const Icon(Icons.image_not_supported),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('${product.productPrice.toStringAsFixed(0)} RSD'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
