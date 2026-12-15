# WearMe

WearMe is a Flutter mobile clothing store simulation for Android and iOS. It uses Firebase Authentication, Cloud Firestore and Storage through the Flutter SDK only, and Provider for state management.

## Tech stack

- Flutter and Dart
- Provider
- Firebase (Firebase Core, Authentication, Cloud Firestore and Storage)
- Material 3
- Provider state management

## Features

- Product browsing, search, cart, wishlist and recently viewed products
- Authentication, checkout, order tracking, community posts, comments and reviews
- Administrator panel for product and order management, user blocking/roles,
  and moderation of posts, comments and reviews

## Run

```bash
flutter pub get
flutter run
```

Add the Firebase Android and iOS configuration files manually before initializing Firebase features.

## Five-part build plan

1. **Completed** — Project foundation, theme, shared widgets and Home screen.
2. **Completed** — Search, cart, wishlist, viewed products and product interactions.
3. **Completed** — Authentication, user profiles and Firestore-backed products.
4. **Completed** — Checkout, orders, posts, comments and reviews.
5. **Completed** — Administrator dashboard and management screens.
