import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/wishlist_provider.dart';
import 'package:wearme/services/my_app_functions.dart';

class HeartButtonWidget extends StatelessWidget {
  const HeartButtonWidget({
    super.key,
    required this.productId,
    this.bkgColor,
    this.size = 22,
  });

  final String productId;
  final Color? bkgColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final wishlistProvider = context.watch<WishlistProvider>();
    final isWishlisted =
        wishlistProvider.isProdinWishlist(productId: productId);
    return Material(
      color: bkgColor ?? Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
        visualDensity: VisualDensity.compact,
        onPressed: () {
          if (!MyAppFunctions.requireLogin(context: context)) return;
          wishlistProvider.addOrRemoveFromWishlist(productId: productId);
        },
        icon: Icon(
          isWishlisted ? Icons.favorite : Icons.favorite_border,
          size: size,
          color: isWishlisted ? Colors.red : null,
        ),
      ),
    );
  }
}
