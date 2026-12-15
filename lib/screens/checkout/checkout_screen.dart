import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/app_constants.dart';
import 'package:wearme/consts/validator.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/orders_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/screens/inner_screen/orders/orders_screen.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/services/payment_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  static const routeName = '/CheckoutScreen';

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  final _holderController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final PaymentService _paymentService = AppConstants.useMockPayment
      ? MockPaymentService()
      : HttpPaymentService();
  bool _saveAddress = false;
  bool _isPaying = false;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(
      text: context.read<UserProvider>().getUserModel?.userAddress ?? '',
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    _holderController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final products = context.watch<ProductsProvider>();
    final items = cart.getCartitems.values.toList(growable: false);
    final total = cart.getTotal(productsProvider: products);
    final canCheckout = items.isNotEmpty &&
        items.every((item) {
          final product = products.findByProductId(item.productId);
          return product != null && product.productQuantity >= item.quantity;
        });

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: products.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Order summary',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  for (final item in items)
                    Builder(
                      builder: (context) {
                        final product =
                            products.findByProductId(item.productId);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            product?.productTitle ?? 'Unavailable item',
                          ),
                          subtitle: Text(
                            'Size ${item.size} - Qty ${item.quantity}',
                          ),
                          trailing: Text(
                            '${((product?.productPrice ?? 0) * item.quantity).toStringAsFixed(0)} RSD',
                          ),
                        );
                      },
                    ),
                  const Divider(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Total: ${total.toStringAsFixed(0)} RSD',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Delivery address',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _addressController,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      border: OutlineInputBorder(),
                    ),
                    validator: MyValidators.addressValidator,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Save as default address'),
                    value: _saveAddress,
                    onChanged: (value) => setState(() => _saveAddress = value),
                  ),
                  const SizedBox(height: 16),
                  Text('Card details',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _holderController,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.creditCardName],
                    decoration: const InputDecoration(
                      labelText: 'Cardholder name',
                      border: OutlineInputBorder(),
                    ),
                    validator: MyValidators.cardHolderValidator,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.creditCardNumber],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _CardNumberFormatter(),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Card number',
                      border: const OutlineInputBorder(),
                      suffixText: MyValidators.detectCardBrand(
                        _numberController.text,
                      ),
                    ),
                    validator: MyValidators.cardNumberValidator,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _expiryController,
                          keyboardType: TextInputType.datetime,
                          autofillHints: const [
                            AutofillHints.creditCardExpirationDate,
                          ],
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[\d/]'),
                            ),
                            _ExpiryFormatter(),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Expiry (MM/YY)',
                            border: OutlineInputBorder(),
                          ),
                          validator: MyValidators.expiryValidator,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _cvvController,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          autofillHints: const [
                            AutofillHints.creditCardSecurityCode,
                          ],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'CVV',
                            border: OutlineInputBorder(),
                          ),
                          validator: MyValidators.cvvValidator,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (!canCheckout)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Your cart is empty or some items are out of stock. '
                        'Please return to your cart and update it.',
                      ),
                    ),
                  FilledButton(
                    onPressed: !canCheckout || _isPaying ? null : _pay,
                    child: _isPaying
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text('Pay ${total.toStringAsFixed(0)} RSD'),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    if (!MyAppFunctions.requireLogin(context: context)) return;
    final userProvider = context.read<UserProvider>();
    final cart = context.read<CartProvider>();
    final products = context.read<ProductsProvider>();
    final orders = context.read<OrdersProvider>();
    final items = cart.getCartitems.values.toList(growable: false);
    final amount = cart.getTotal(productsProvider: products);
    final address = _addressController.text.trim();
    final card = CardDetails(
      holder: _holderController.text.trim(),
      number: _numberController.text,
      expiry: _expiryController.text.trim(),
      cvv: _cvvController.text,
    );
    final hasInsufficientStock = items.any((item) {
      final product = products.findByProductId(item.productId);
      return product == null || product.productQuantity < item.quantity;
    });
    if (items.isEmpty || hasInsufficientStock) {
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: 'Your cart is empty or some items are out of stock.',
        fct: () {},
      );
      return;
    }
    setState(() => _isPaying = true);
    try {
      if (_saveAddress) {
        await userProvider.updateUserAddress(address);
        if (!mounted) return;
      }

      final orderId = FirebaseFirestore.instance.collection('orders').doc().id;
      final payment = await _paymentService.charge(
        amount: amount,
        currency: 'RSD',
        card: card,
        orderRef: orderId,
      );
      if (!payment.success) {
        if (!mounted) return;
        await MyAppFunctions.showErrorOrWarningDialog(
          context: context,
          subtitle: payment.message ?? 'Payment was declined.',
          fct: () {},
        );
        return;
      }

      await orders.placeOrder(
            orderId: orderId,
            cartItems: items,
            productsProvider: products,
            address: address,
            paymentResult: payment,
            cardBrand: card.brand,
            cardLast4: card.last4,
          );
      await cart.clearCart();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/user/check.png',
                height: 64,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.check_circle, size: 64),
              ),
              const SizedBox(height: 12),
              const Text('Your order has been placed.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  OrdersScreen.routeName,
                  (route) => route.isFirst,
                );
              },
              child: const Text('View orders'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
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
      if (mounted) setState(() => _isPaying = false);
    }
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 16 ? digits.substring(0, 16) : digits;
    final formatted = limited.replaceAllMapped(
      RegExp(r'.{1,4}'),
      (match) => '${match.group(0)} ',
    ).trimRight();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;
    final value = limited.length > 2
        ? '${limited.substring(0, 2)}/${limited.substring(2)}'
        : limited;
    return TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }
}
