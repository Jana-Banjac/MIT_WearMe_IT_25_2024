import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/app_constants.dart';
import 'package:wearme/consts/validator.dart';
import 'package:wearme/models/product_model.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/admin/dashboard_btn.dart';
import 'package:wearme/widgets/products/product_image.dart';

class EditUploadProductForm extends StatefulWidget {
  const EditUploadProductForm({super.key});

  static const routeName = '/EditUploadProductForm';

  @override
  State<EditUploadProductForm> createState() => _EditUploadProductFormState();
}

class _EditUploadProductFormState extends State<EditUploadProductForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _brandController = TextEditingController();
  final _materialController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _urlImages = <String>[];
  final _existingImages = <String>[];
  final _selectedSizes = <String>{};
  ProductModel? _product;
  String? _category;
  String? _brandChoice;
  bool _isSaving = false;
  bool _saved = false;
  bool _initialized = false;

  bool get _isEditing => _product != null;
  int get _imageCount => _existingImages.length + _urlImages.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is ProductModel) {
      _product = argument;
      _titleController.text = argument.productTitle;
      _brandController.text = argument.productBrand;
      _brandChoice = AppConstants.brandsList.contains(argument.productBrand)
          ? argument.productBrand
          : 'Other';
      _category = argument.productCategory;
      _materialController.text = argument.productMaterial;
      _priceController.text = argument.productPrice.toString();
      _stockController.text = argument.productQuantity.toString();
      _descriptionController.text = argument.productDescription;
      _existingImages.addAll(argument.productImages);
      _selectedSizes.addAll(argument.productSizes);
    } else {
      _brandChoice = AppConstants.brandsList.first;
      _category = AppConstants.productCategories.first;
      _stockController.text = '0';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _brandController.dispose();
    _materialController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdminAccessGuard(
        child: WillPopScope(
          onWillPop: _confirmDiscard,
          child: Scaffold(
            appBar: AppBar(
              title: Text(_isEditing ? 'Edit product' : 'Add product'),
              actions: [
                IconButton(
                  tooltip: 'Clear form',
                  onPressed: _isSaving ? null : _clearForm,
                  icon: const Icon(Icons.cleaning_services_outlined),
                ),
              ],
            ),
            body: Stack(
              children: [
                Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(labelText: 'Title'),
                        validator: MyValidators.uploadProdTexts,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _brandChoice,
                        decoration: const InputDecoration(labelText: 'Brand'),
                        items: [
                          ...AppConstants.brandsList.map(
                            (brand) => DropdownMenuItem(
                              value: brand,
                              child: Text(brand),
                            ),
                          ),
                          const DropdownMenuItem(
                            value: 'Other',
                            child: Text('Other / enter brand'),
                          ),
                        ],
                        onChanged: _isSaving
                            ? null
                            : (value) => setState(() {
                                  _brandChoice = value;
                                  if (value != null && value != 'Other') {
                                    _brandController.text = value;
                                  } else {
                                    _brandController.clear();
                                  }
                                }),
                      ),
                      if (_brandChoice == 'Other') ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _brandController,
                          decoration:
                              const InputDecoration(labelText: 'Brand name'),
                          validator: MyValidators.uploadProdTexts,
                        ),
                      ],
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _category,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                        items: AppConstants.productCategories
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _category = value),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Price (RSD)',
                        ),
                        validator: _validatePrice,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(labelText: 'Stock'),
                        validator: _validateStock,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _materialController,
                        decoration:
                            const InputDecoration(labelText: 'Material'),
                        validator: MyValidators.uploadProdTexts,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Sizes (select at least one)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Wrap(
                        spacing: 8,
                        children: AppConstants.sizesList.map((size) {
                          final selected = _selectedSizes.contains(size);
                          return FilterChip(
                            label: Text(size),
                            selected: selected,
                            onSelected: _isSaving
                                ? null
                                : (value) => setState(() {
                                      if (value) {
                                        _selectedSizes.add(size);
                                      } else {
                                        _selectedSizes.remove(size);
                                      }
                                    }),
                          );
                        }).toList(),
                      ),
                      if (_selectedSizes.isEmpty)
                        const Text(
                          'Select at least one size.',
                          style: TextStyle(color: Colors.red),
                        ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        minLines: 3,
                        maxLines: 6,
                        decoration:
                            const InputDecoration(labelText: 'Description'),
                        validator: MyValidators.uploadProdTexts,
                      ),
                      const SizedBox(height: 20),
                      Text('Images', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _imageUrlController,
                              keyboardType: TextInputType.url,
                              decoration: const InputDecoration(
                                labelText: 'Image URL (optional)',
                                hintText: 'https://...',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: _isSaving || _imageCount >= 5
                                ? null
                                : _addImageUrl,
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                      if (_existingImages.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 112,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              ..._existingImages.map(
                                (url) => _ImagePreview(
                                  key: ValueKey('existing:$url'),
                                  child: ProductImageWidget(
                                    url: url,
                                    fit: BoxFit.cover,
                                  ),
                                  onRemove: () => setState(() {
                                    _existingImages.remove(url);
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      ..._urlImages.map(
                        (url) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.link),
                          title: Text(
                            url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: 'Remove image URL',
                            onPressed: () =>
                                setState(() => _urlImages.remove(url)),
                            icon: const Icon(Icons.close),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _isSaving ? null : _save,
                        icon: const Icon(Icons.save_outlined),
                        label: Text(_isEditing ? 'Save changes' : 'Add product'),
                      ),
                    ],
                  ),
                ),
                if (_isSaving)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black26,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );

  String? _validatePrice(String? value) {
    final price = double.tryParse((value ?? '').replaceAll(',', '.'));
    if (price == null || !price.isFinite || price <= 0) {
      return 'Enter a price greater than 0.';
    }
    return null;
  }

  String? _validateStock(String? value) {
    final stock = int.tryParse(value ?? '');
    if (stock == null || stock < 0) return 'Enter a whole number >= 0.';
    return null;
  }

  void _addImageUrl() {
    final url = _imageUrlController.text.trim();
    final error = MyValidators.imageUrlValidator(url);
    if (url.isEmpty) return;
    if (error != null ||
        (!url.startsWith('http://') && !url.startsWith('https://'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Enter an http or https image URL.')),
      );
      return;
    }
    if (_imageCount >= 5) return;
    setState(() {
      _urlImages.add(url);
      _imageUrlController.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSizes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one size.')),
      );
      return;
    }
    final brand = _brandChoice == 'Other'
        ? _brandController.text.trim()
        : _brandChoice ?? '';
    final data = ProductModel(
      productId: _product?.productId ?? '',
      productTitle: _titleController.text.trim(),
      productCategory: _category ?? '',
      productBrand: brand,
      productMaterial: _materialController.text.trim(),
      productDescription: _descriptionController.text.trim(),
      productPrice:
          double.parse(_priceController.text.trim().replaceAll(',', '.')),
      productQuantity: int.parse(_stockController.text.trim()),
      productSizes: _selectedSizes.toList(),
      productImages: [..._existingImages, ..._urlImages],
      createdAt: _product?.createdAt,
    );
    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await context.read<ProductsProvider>().updateProduct(
              data: data,
            );
      } else {
        await context.read<ProductsProvider>().addProduct(
              data: data,
            );
      }
      if (!mounted) return;
      _saved = true;
      await Fluttertoast.showToast(
        msg: _isEditing ? 'Product updated' : 'Product added',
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
        subtitle: 'Unable to save product: $error',
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _clearForm() {
    setState(() {
      _titleController.clear();
      _brandController.clear();
      _brandChoice = 'Other';
      _category = AppConstants.productCategories.first;
      _materialController.clear();
      _priceController.clear();
      _stockController.text = '0';
      _descriptionController.clear();
      _imageUrlController.clear();
      _urlImages.clear();
      _existingImages.clear();
      _selectedSizes.clear();
    });
  }

  Future<bool> _confirmDiscard() async {
    if (_saved || !_hasUnsavedChanges) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('Your product changes have not been saved.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep editing'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }

  bool get _hasUnsavedChanges =>
      _isEditing
          ? _titleController.text != _product!.productTitle ||
              _brandController.text != _product!.productBrand ||
              _category != _product!.productCategory ||
              _materialController.text != _product!.productMaterial ||
              _priceController.text != _product!.productPrice.toString() ||
              _stockController.text != _product!.productQuantity.toString() ||
              _descriptionController.text != _product!.productDescription ||
              !_selectedSizes.containsAll(_product!.productSizes) ||
              !_product!.productSizes.toSet().containsAll(_selectedSizes) ||
              _existingImages.length != _product!.productImages.length ||
              !_existingImages.asMap().entries.every(
                (entry) => _product!.productImages[entry.key] == entry.value,
              ) ||
              _urlImages.isNotEmpty
          : _titleController.text.isNotEmpty ||
              _brandChoice != AppConstants.brandsList.first ||
              _brandController.text.isNotEmpty ||
              _category != AppConstants.productCategories.first ||
              _materialController.text.isNotEmpty ||
              _priceController.text.isNotEmpty ||
              _stockController.text != '0' ||
              _descriptionController.text.isNotEmpty ||
              _selectedSizes.isNotEmpty ||
              _imageCount > 0;
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({
    super.key,
    required this.child,
    required this.onRemove,
  });

  final Widget child;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: SizedBox(
          width: 104,
          height: 104,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: child,
              ),
              Positioned(
                top: 2,
                right: 2,
                child: IconButton.filledTonal(
                  visualDensity: VisualDensity.compact,
                  onPressed: onRemove,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ),
            ],
          ),
        ),
      );
}
