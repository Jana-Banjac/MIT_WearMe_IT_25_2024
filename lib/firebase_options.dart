import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase options for the WearMe project (wearme-cdea4).
/// Web is configured. Android and iOS need their own app registration
/// (google-services.json / GoogleService-Info.plist) before use.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        throw UnsupportedError(
          'Android is not configured yet. Register an Android app in the Firebase Console '
          'and run flutterfire configure (or add the values here).',
        );
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'iOS is not configured yet. Register an iOS app in the Firebase Console '
          'and run flutterfire configure (or add the values here).',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD66PCGGNlpdf1zkU_7-oiRq43uMPpUKDQ',
    appId: '1:306110178700:web:81d07774f2b510745522a9',
    messagingSenderId: '306110178700',
    projectId: 'wearme-cdea4',
    authDomain: 'wearme-cdea4.firebaseapp.com',
    storageBucket: 'wearme-cdea4.firebasestorage.app',
    measurementId: 'G-5G2X5ZWPPM',
  );
}
