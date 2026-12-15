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
4. Publish and adapt the recommended security rules below before adding real data.
5. Promote the first administrator manually in the Firebase Console: open
   **Firestore Database → users → {uid}** for the intended account and set
   `userRole` to the string `admin`. Do not let users choose their own role.

Products can be managed from the in-app admin panel. Documents use the
following fields:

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

## Recommended Firestore rules

These rules allow public product/content reads, restrict product writes to
administrators, expose all user documents only to administrators, and reserve
role/block changes for an administrator other than the affected account.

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
      allow read: if signedIn()
        && (request.auth.uid == uid || isAdmin());
      allow create: if signedIn()
        && request.auth.uid == uid
        && request.resource.data.userRole == 'user'
        && (!('isBlocked' in request.resource.data)
            || request.resource.data.isBlocked == false);
      allow update: if (
          signedIn()
          && request.auth.uid == uid
          && !request.resource.data.diff(resource.data).affectedKeys()
                .hasAny(['userRole', 'isBlocked'])
        ) || (
          isAdmin()
          && request.auth.uid != uid
          && request.resource.data.diff(resource.data).affectedKeys()
               .hasOnly(['userRole', 'isBlocked'])
          && (!request.resource.data.diff(resource.data).affectedKeys()
                   .hasAny(['userRole'])
              || request.resource.data.userRole in ['user', 'admin'])
          && (!request.resource.data.diff(resource.data).affectedKeys()
                   .hasAny(['isBlocked'])
              || request.resource.data.isBlocked is bool)
        );
      allow delete: if false;
    }

    match /products/{productId} {
      allow read: if true;
      allow write: if isAdmin();
    }

    match /orders/{orderId} {
      allow create: if signedIn()
        && request.resource.data.userId == request.auth.uid
        && request.resource.data.status == 'pending';
      allow read: if signedIn()
        && (resource.data.userId == request.auth.uid || isAdmin());
      allow update: if (
          isAdmin()
          && request.resource.data.diff(resource.data).affectedKeys()
               .hasOnly(['status'])
          && request.resource.data.status in
               ['pending', 'processing', 'shipped', 'delivered', 'cancelled']
        ) || (
          signedIn()
          && resource.data.userId == request.auth.uid
          && resource.data.status == 'pending'
          && request.resource.data.status == 'cancelled'
          && request.resource.data.diff(resource.data).affectedKeys()
               .hasOnly(['status'])
        );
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
        && (resource.data.userId == request.auth.uid || isAdmin());
    }

    match /comments/{commentId} {
      allow read: if true;
      allow create: if signedIn()
        && request.resource.data.userId == request.auth.uid;
      allow update: if false;
      allow delete: if signedIn()
        && (resource.data.userId == request.auth.uid
            || get(/databases/$(database)/documents/posts/$(resource.data.postId))
                 .data.userId == request.auth.uid
            || isAdmin());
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
        && (resource.data.userId == request.auth.uid || isAdmin());
    }
  }
}
```

The client also writes `userCart` and `userWish` arrays on the owner's user
document; the owner update rule permits those fields while protecting
`userRole` and `isBlocked`. Product stock writes remain admin-only in these
recommended rules, so client-side checkout stock decrement needs a separately
designed, validated Firestore rule strategy before checkout can run under them.
Do not allow arbitrary customer writes to product stock, and do not ship the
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
