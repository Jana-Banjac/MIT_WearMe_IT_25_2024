import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'assets_manager.dart';

class MyAppFunctions {
  static bool _blockedDialogVisible = false;

  static Future<void> showBlockedAccountDialog({
    required BuildContext context,
  }) async {
    if (_blockedDialogVisible) return;
    _blockedDialogVisible = true;
    try {
      await showErrorOrWarningDialog(
        context: context,
        subtitle:
            'Your account has been blocked. Contact the administrator.',
        fct: () {},
      );
    } finally {
      _blockedDialogVisible = false;
    }
  }

  static bool requireLogin({required BuildContext context}) {
    try {
      if (Firebase.apps.isNotEmpty &&
          FirebaseAuth.instance.currentUser != null) {
        return true;
      }
    } on FirebaseException catch (error) {
      unawaited(
        showErrorOrWarningDialog(
          context: context,
          subtitle: error.message ?? error.code,
          fct: () {},
        ),
      );
      return false;
    } catch (error) {
      unawaited(
        showErrorOrWarningDialog(
          context: context,
          subtitle: 'Unable to check sign-in status: $error',
          fct: () {},
        ),
      );
      return false;
    }

    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: const Text('Please login to use this feature'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushNamed(context, '/LoginScreen');
              },
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
    return false;
  }

  static Future<void> showErrorOrWarningDialog({
    required BuildContext context,
    required String subtitle,
    bool isError = true,
    required VoidCallback fct,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              isError ? AssetsManager.warning : AssetsManager.caution,
              height: 60,
              errorBuilder: (_, __, ___) => Icon(
                isError ? Icons.error_outline : Icons.warning_amber_rounded,
                size: 60,
              ),
            ),
            const SizedBox(height: 12),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          if (!isError)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              fct();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static Future<void> imagePickerDialog({
    required BuildContext context,
    required VoidCallback cameraFCT,
    required VoidCallback galleryFCT,
    required VoidCallback removeFCT,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose image'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                cameraFCT();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                galleryFCT();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Remove'),
              onTap: () {
                Navigator.pop(context);
                removeFCT();
              },
            ),
          ],
        ),
      ),
    );
  }
}
