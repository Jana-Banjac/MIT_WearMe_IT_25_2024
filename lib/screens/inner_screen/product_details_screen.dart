import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/widgets/title_text.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key});

  static const routeName = '/ProductDetailsScreen';

  @override
  Widget build(BuildContext context) {
    final productId = ModalRoute.of(context)?.settings.arguments as String?;
    final product = productId == null
        ? null
        : context.read<ProductsProvider>().findByProductId(productId);
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: Center(
        child: TitlesTextWidget(
          label: product?.productTitle ?? 'Product details',
        ),
      ),
    );
  }
}
