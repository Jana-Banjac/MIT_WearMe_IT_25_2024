# Firebase setup

The app uses Firebase Authentication, Cloud Firestore, and Cloud Storage through
their Flutter SDKs. Create a Firebase project and register the Android and iOS
apps with the identifiers from the platform projects. Because the app calls
`Firebase.initializeApp()` with generated platform options, configure the
project using FlutterFire. Add `google-services.json` to `android/app/` and
apply the Google Services Gradle plugin as described by Firebase's Android
setup instructions. Add `GoogleService-Info.plist` to the iOS Runner target in
Xcode. The iOS camera and photo-library usage descriptions are already
declared in `Info.plist`.

## Firebase configuration

1. Install and sign in to the Firebase CLI:

   ```sh
   npm install -g firebase-tools
   firebase login
   ```

2. Activate the FlutterFire CLI:

   ```sh
   dart pub global activate flutterfire_cli
   ```

3. Generate platform configuration:

   ```sh
   flutterfire configure
   ```

   Pick the Firebase project and select Android, iOS, and Web. This overwrites
   `lib/firebase_options.dart` with the real project values used by the app.

4. Fully stop and restart the app after configuring; hot reload is not enough.

5. In the Firebase Console, enable **Authentication → Sign-in method →
   Email/Password**.

6. Ensure `android/app/google-services.json` exists for Android and
   `ios/Runner/GoogleService-Info.plist` exists for iOS.

## Console configuration

1. In **Authentication → Sign-in method**, enable **Email/Password**.
2. Create a Cloud Firestore database in the region you intend to use.
3. Create a Cloud Storage bucket.
4. Publish and adapt the starter security rules below before adding real data.
5. To grant administrator access, change that user's `userRole` to `admin` from
   the Firebase Console. Do not let clients choose their own role.

The app has no admin product-entry screen until part 5. Until then, add product
documents manually in the Firestore `products` collection. Use each document's
ID as `productId`, and provide:

| Field | Firestore type |
| --- | --- |
| `productId` | string |
| `productTitle` | string |
| `productPrice` | number |
| `productCategory` | string |
| `productBrand` | string |
| `productMaterial` | string |
| `productSizes` | array of strings |
| `productDescription` | string |
| `productImages` | array of image URL strings |
| `productQuantity` | integer |
| `createdAt` | timestamp |

Use the category names expected by the app (`Women`, `Men`, `Accessories`) and
store image URLs that the client can read.

## Starter Firestore rules

These rules allow each account to access its own user document, allow public
product reads, and restrict product writes to users whose role is `admin`.
They prevent users from changing their own role. The app also needs the
collection rules below for cart/wishlist sync, orders, community posts, comments,
and reviews.

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function signedIn() {
      return request.auth != null;
    }

    function isAdmin() {
      return signedIn()
        && get(/databases/$(database)/documents/users/$(request.auth.uid))
             .data.userRole == 'admin';
    }

    match /users/{uid} {
      allow read: if signedIn() && request.auth.uid == uid;
      allow create: if signedIn()
        && request.auth.uid == uid
        && request.resource.data.userRole == 'user';
      allow update: if signedIn()
        && request.auth.uid == uid
        && request.resource.data.userRole == resource.data.userRole;
      allow delete: if signedIn() && request.auth.uid == uid;
    }

    match /products/{productId} {
      allow read: if true;
      allow write: if isAdmin();
    }

    match /orders/{orderId} {
      allow create: if signedIn()
        && request.resource.data.userId == request.auth.uid
        && request.resource.data.status == 'pending';
      allow read: if signedIn() && resource.data.userId == request.auth.uid;
      allow update: if signedIn()
        && resource.data.userId == request.auth.uid
        && resource.data.status == 'pending'
        && request.resource.data.status == 'cancelled'
        && request.resource.data.diff(resource.data).affectedKeys()
             .hasOnly(['status']);
      allow delete: if false;
    }

    match /posts/{postId} {
      allow read: if true;
      allow create: if signedIn()
        && request.resource.data.userId == request.auth.uid;
      allow update: if signedIn()
        && resource.data.userId == request.auth.uid
        && request.resource.data.userId == resource.data.userId;
      allow delete: if signedIn()
        && resource.data.userId == request.auth.uid;
    }

    match /comments/{commentId} {
      allow read: if true;
      allow create: if signedIn()
        && request.resource.data.userId == request.auth.uid;
      allow update: if false;
      allow delete: if signedIn()
        && (resource.data.userId == request.auth.uid
            || get(/databases/$(database)/documents/posts/$(resource.data.postId))
                 .data.userId == request.auth.uid);
    }

    match /reviews/{reviewId} {
      allow read: if true;
      allow create: if signedIn()
        && request.resource.data.userId == request.auth.uid
        && request.resource.data.rating is int
        && request.resource.data.rating >= 1
        && request.resource.data.rating <= 5;
      allow update: if signedIn()
        && resource.data.userId == request.auth.uid
        && request.resource.data.userId == resource.data.userId
        && request.resource.data.productId == resource.data.productId
        && request.resource.data.rating is int
        && request.resource.data.rating >= 1
        && request.resource.data.rating <= 5;
      allow delete: if signedIn()
        && resource.data.userId == request.auth.uid;
    }
  }
}
```

The client also writes `userCart` and `userWish` arrays on the owner's user
document. The existing user update rule permits those updates while protecting
`userRole`. The checkout client updates product stock in the same Firestore
transaction that creates an order. Do not solve that by allowing arbitrary
customer writes to `productQuantity`: this starter product rule intentionally
remains admin-only. A production deployment must enforce order-backed stock
changes in trusted server logic or replace this part with a carefully validated
rule design before checkout can run under these rules. Do not ship the
client-side payment placeholder as a real card processor.

## Required Firestore indexes

Create these composite indexes if Firestore prompts for them:

| Collection | Fields |
| --- | --- |
| `orders` | `userId` ascending, `createdAt` descending |
| `comments` | `postId` ascending, `createdAt` ascending |
| `reviews` | `productId` ascending, `createdAt` descending |
| `reviews` | `productId` ascending, `userId` ascending |

## Starter Storage rules

These starter rules make stored images readable by the app and require
authentication for uploads, as a baseline only. Add path ownership, file-size,
and content-type checks before production use.

```text
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```
