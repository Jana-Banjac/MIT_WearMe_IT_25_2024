import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:wearme/consts/app_constants.dart';
import 'package:wearme/consts/validator.dart';

abstract class PaymentService {
  Future<PaymentResult> charge({
    required double amount,
    required String currency,
    required CardDetails card,
    required String orderRef,
  });
}

class PaymentResult {
  const PaymentResult({
    required this.success,
    this.transactionId,
    this.message,
  });

  final bool success;
  final String? transactionId;
  final String? message;
}

class CardDetails {
  const CardDetails({
    required this.holder,
    required this.number,
    required this.expiry,
    required this.cvv,
  });

  final String holder;
  final String number;
  final String expiry;
  final String cvv;

  String get digits => number.replaceAll(RegExp(r'\D'), '');
  String get last4 =>
      digits.length >= 4 ? digits.substring(digits.length - 4) : '';
  String get brand => MyValidators.detectCardBrand(digits);
}

class HttpPaymentService implements PaymentService {
  HttpPaymentService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<PaymentResult> charge({
    required double amount,
    required String currency,
    required CardDetails card,
    required String orderRef,
  }) async {
    final uri = Uri.parse(AppConstants.paymentApiUrl);
    if (uri.scheme != 'https') {
      return const PaymentResult(
        success: false,
        message: 'Payment endpoint must use HTTPS.',
      );
    }
    try {
      final response = await _client
          .post(
            uri,
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({
              'amount': amount,
              'currency': currency,
              'orderRef': orderRef,
              'card': {
                'holder': card.holder,
                'number': card.digits,
                'expiry': card.expiry,
                'cvv': card.cvv,
              },
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return PaymentResult(
          success: false,
          message: 'Payment provider returned HTTP ${response.statusCode}.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const PaymentResult(
          success: false,
          message: 'Payment provider returned an invalid response.',
        );
      }
      final status = decoded['status'];
      final transactionId = decoded['transactionId'];
      final message = decoded['message'];
      if ((status != 'success' && status != 'failed') ||
          (transactionId != null && transactionId is! String) ||
          (message != null && message is! String)) {
        return const PaymentResult(
          success: false,
          message: 'Payment provider returned an invalid response.',
        );
      }
      return PaymentResult(
        success: status == 'success',
        transactionId: transactionId as String?,
        message: message as String?,
      );
    } on TimeoutException {
      return const PaymentResult(
        success: false,
        message: 'Payment request timed out. Please try again.',
      );
    } on http.ClientException {
      return const PaymentResult(
        success: false,
        message: 'Unable to reach the payment provider.',
      );
    } on FormatException {
      return const PaymentResult(
        success: false,
        message: 'Payment provider returned invalid JSON.',
      );
    }
  }
}

class MockPaymentService implements PaymentService {
  @override
  Future<PaymentResult> charge({
    required double amount,
    required String currency,
    required CardDetails card,
    required String orderRef,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (card.digits == '4000000000000002') {
      return const PaymentResult(
        success: false,
        message: 'The card was declined.',
      );
    }
    return PaymentResult(
      success: true,
      transactionId: orderRef,
      message: 'Payment approved',
    );
  }
}
