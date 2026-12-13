import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/cart_model.dart';
import 'package:wearme/models/product_model.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/screens/cart/quantity_btm_sheet.dart';
import 'package:wearme/widgets/products/heart_btn.dart';

class CartWidget extends StatelessWidget {
  const CartWidget({
    super.key,
    required this.cartItem,
    required this.product,
  });

  final CartModel cartItem;
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            SizedBox(
              width: 82,
              height: 100,
              child: FancyShimmerImage(
                imageUrl: product.productImage,
                boxFit: BoxFit.cover,
                errorWidget: const Icon(Icons.image_not_supported),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('Size: ${cartItem.size}'),
                  Text('${product.productPrice.toStringAsFixed(0)} RSD each'),
                  Text(
                    'Line total: '
                    '${(product.productPrice * cartItem.quantity).toStringAsFixed(0)} RSD',
                  ),
                  OutlinedButton(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      builder: (_) => QuantityBottomSheetWidget(
                        cartKey: cartItem.cartId,
                        currentQty: cartItem.quantity,
                        stock: product.productQuantity,
                      ),
                    ),
                    child: Text('Qty: ${cartItem.quantity}'),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                HeartButtonWidget(
                  productId: product.productId,
                  size: 20,
                ),
                IconButton(
                  tooltip: 'Remove item',
                  onPressed: () => context.read<CartProvider>().removeOneItem(
                        cartItem.cartId,
                      ),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
