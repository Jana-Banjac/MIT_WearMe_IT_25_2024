import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:wearme/models/wishlist_model.dart';

class WishlistProvider extends ChangeNotifier {
  final Map<String, WishlistModel> _wishlistItems = {};
  Future<void> _writeQueue = Future<void>.value();
  String? _loadedUserId;
  String? _error;

  Map<String, WishlistModel> get getWishlists =>
      Map.unmodifiable(_wishlistItems);
  String? get error => _error;

  Future<void> fetchWishlist() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      clearLocalWishlist();
      return;
    }
    if (_loadedUserId != user.uid) {
      _wishlistItems.clear();
      _loadedUserId = user.uid;
      notifyListeners();
    }
    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (FirebaseAuth.instance.currentUser?.uid != user.uid) return;
      final rawItems = document.data()?['userWish'];
      _wishlistItems.clear();
      if (rawItems is List) {
        for (final rawItem in rawItems.whereType<Map>()) {
          final item = Map<String, dynamic>.from(rawItem);
          final productId = item['productId'] as String?;
          if (productId == null || productId.isEmpty) continue;
          final wishlistId = item['wishlistId'] as String? ?? productId;
          _wishlistItems[wishlistId] =
              WishlistModel(wishlistId: wishlistId, productId: productId);
        }
      }
      _error = null;
      notifyListeners();
    } on FirebaseException catch (error) {
      _error = error.message ?? error.code;
      notifyListeners();
      rethrow;
    }
  }

  void addOrRemoveFromWishlist({required String productId}) {
    if (_wishlistItems.containsKey(productId)) {
      _wishlistItems.remove(productId);
    } else {
      _wishlistItems[productId] =
          WishlistModel(wishlistId: productId, productId: productId);
    }
    notifyListeners();
    unawaited(_persistWishlist());
  }

  bool isProdinWishlist({required String productId}) =>
      _wishlistItems.containsKey(productId);

  void clearLocalWishlist({bool persist = true}) {
    _wishlistItems.clear();
    if (FirebaseAuth.instance.currentUser == null) _loadedUserId = null;
    notifyListeners();
    if (persist) unawaited(_persistWishlist());
  }

  Future<void> _persistWishlist() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Future<void>.value();
    final serializedItems = _wishlistItems.values
        .map(
          (item) => {
            'wishlistId': item.wishlistId,
            'productId': item.productId,
          },
        )
        .toList(growable: false);
    _writeQueue = _writeQueue.then((_) async {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
          {'userWish': serializedItems},
          SetOptions(merge: true),
        );
        _error = null;
      } on FirebaseException catch (error) {
        _error = error.message ?? error.code;
      } finally {
        notifyListeners();
      }
    });
    return _writeQueue;
  }
}
