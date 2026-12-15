import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/product_model.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/screens/admin/edit_upload_product_form.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/admin/admin_product_tile.dart';
import 'package:wearme/widgets/admin/dashboard_btn.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  static const routeName = '/AdminProductsScreen';

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _deletingProductId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdminAccessGuard(
        child: Scaffold(
          appBar: AppBar(title: const Text('Manage products')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _deletingProductId != null
                ? null
                : () => Navigator.pushNamed(
                      context,
                      EditUploadProductForm.routeName,
                    ),
            icon: const Icon(Icons.add),
            label: const Text('Add product'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Search products',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () => setState(() {
                              _query = '';
                              _searchController.clear();
                            }),
                            icon: const Icon(Icons.close),
                          ),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Consumer<ProductsProvider>(
                      builder: (context, provider, _) {
                        if (provider.isLoading && provider.getProducts.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (provider.error != null &&
                            provider.getProducts.isEmpty) {
                          return Center(child: Text(provider.error!));
                        }
                        final query = _query.trim().toLowerCase();
                        final products =
                            provider.getProducts.values.where((item) {
                          return query.isEmpty ||
                              item.productTitle.toLowerCase().contains(query) ||
                              item.productBrand.toLowerCase().contains(query) ||
                              item.productCategory
                                  .toLowerCase()
                                  .contains(query);
                        }).toList()
                              ..sort(
                                (a, b) =>
                                    a.productTitle.compareTo(b.productTitle),
                              );
                        if (products.isEmpty) {
                          return const Center(
                            child: Text('No products found.'),
                          );
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 320,
                            mainAxisExtent: 420,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: products.length,
                          itemBuilder: (context, index) => AdminProductTile(
                            product: products[index],
                            onEdit: _deletingProductId == null
                                ? () => Navigator.pushNamed(
                                      context,
                                      EditUploadProductForm.routeName,
                                      arguments: products[index],
                                    )
                                : () {},
                            onDelete: _deletingProductId == null
                                ? () => _deleteProduct(products[index])
                                : () {},
                          ),
                        );
                      },
                    ),
                    if (_deletingProductId != null)
                      const Positioned.fill(
                        child: ColoredBox(
                          color: Colors.black26,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Future<void> _deleteProduct(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Delete "${product.productTitle}" and its stored images?'),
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
    if (confirmed != true || !mounted) return;
    setState(() => _deletingProductId = product.productId);
    try {
      await context.read<ProductsProvider>().deleteProduct(product.productId);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Product deleted')));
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
        subtitle: 'Unable to delete product: $error',
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _deletingProductId = null);
    }
  }
}
