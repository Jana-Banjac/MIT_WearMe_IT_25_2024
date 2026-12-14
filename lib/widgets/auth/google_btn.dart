import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class GoogleBtnWidget extends StatelessWidget {
  const GoogleBtnWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => Fluttertoast.showToast(msg: 'Coming soon'),
      icon: const Icon(Icons.g_mobiledata, size: 28),
      label: const Text('Continue with Google'),
    );
  }
}
