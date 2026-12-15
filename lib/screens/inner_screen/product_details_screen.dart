import 'package:card_swiper/card_swiper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/product_model.dart';
import 'package:wearme/models/review_model.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/providers/reviews_provider.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/reviews/rating_bar.dart';
import 'package:wearme/widgets/reviews/review_widget.dart';
import 'package:wearme/widgets/products/heart_btn.dart';
import 'package:wearme/widgets/products/product_image.dart';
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
                ? const Center(
                    child: ProductImageWidget(
                      url: '',
                    ),
                  )
                : Swiper(
                    itemCount: product.productImages.length,
                    pagination: const SwiperPagination(
                      builder: SwiperPagination.dots,
                    ),
                    itemBuilder: (context, index) => ProductImageWidget(
                      url: product.productImages[index],
                      width: double.infinity,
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
                _ReviewsSection(productId: product.productId),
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

class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ReviewsProvider>();
    final userId = context.watch<UserProvider>().getUserModel?.userId;
    return StreamBuilder<List<ReviewModel>>(
      stream: provider.reviewsStream(productId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Unable to load reviews: ${snapshot.error}');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final reviews = snapshot.data!;
        final average = reviews.isEmpty
            ? 0.0
            : reviews.fold<int>(0, (sum, review) => sum + review.rating) /
                reviews.length;
        ReviewModel? ownReview;
        for (final review in reviews) {
          if (review.userId == userId) {
            ownReview = review;
            break;
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reviews', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                RatingBar(rating: average, size: 20),
                const SizedBox(width: 8),
                Text('${average.toStringAsFixed(1)} (${reviews.length})'),
              ],
            ),
            TextButton.icon(
              onPressed: () {
                if (!MyAppFunctions.requireLogin(context: context)) return;
                showDialog<void>(
                  context: context,
                  builder: (_) => _ReviewEditorDialog(
                    productId: productId,
                    review: ownReview,
                  ),
                );
              },
              icon: const Icon(Icons.rate_review_outlined),
              label: Text(ownReview == null ? 'Write a review' : 'Edit your review'),
            ),
            if (reviews.isEmpty)
              const Text('No reviews yet.')
            else
              for (final review in reviews)
                ReviewWidget(
                  review: review,
                  isOwnReview: review.userId == userId,
                  onEdit: () => showDialog<void>(
                    context: context,
                    builder: (_) => _ReviewEditorDialog(
                      productId: productId,
                      review: review,
                    ),
                  ),
                  onDelete: () => _deleteReview(context, review),
                ),
          ],
        );
      },
    );
  }

  Future<void> _deleteReview(BuildContext context, ReviewModel review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete review?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<ReviewsProvider>().deleteReview(review.reviewId);
    } on FirebaseException catch (error) {
      if (!context.mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.message ?? error.code,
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

class _ReviewEditorDialog extends StatefulWidget {
  const _ReviewEditorDialog({
    required this.productId,
    required this.review,
  });

  final String productId;
  final ReviewModel? review;

  @override
  State<_ReviewEditorDialog> createState() => _ReviewEditorDialogState();
}

class _ReviewEditorDialogState extends State<_ReviewEditorDialog> {
  late final TextEditingController _controller;
  late int _rating;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.review?.rating ?? 5;
    _controller = TextEditingController(text: widget.review?.comment ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.review == null ? 'Write a review' : 'Edit review'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RatingBar(
              rating: _rating.toDouble(),
              onChanged: (rating) => setState(() => _rating = rating),
              size: 32,
            ),
            TextField(
              controller: _controller,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Comment (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      );

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await context.read<ReviewsProvider>().addReview(
            productId: widget.productId,
            rating: _rating,
            comment: _controller.text,
          );
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.message ?? error.code,
        fct: () {},
      );
    } catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.toString(),
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
