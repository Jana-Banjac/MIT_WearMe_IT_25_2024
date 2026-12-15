import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:wearme/models/review_model.dart';

class ReviewsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ReviewModel>> get allReviewsStream => _firestore
      .collection('reviews')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(ReviewModel.fromDoc).toList(growable: false),
      );

  Stream<List<ReviewModel>> reviewsStream(String productId) => _firestore
      .collection('reviews')
      .where('productId', isEqualTo: productId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(ReviewModel.fromDoc).toList(growable: false),
      );

  Future<void> addReview({
    required String productId,
    required int rating,
    required String comment,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Please sign in to write a review.');
    if (rating < 1 || rating > 5) {
      throw RangeError.range(rating, 1, 5, 'rating');
    }
    final profile = await _firestore.collection('users').doc(user.uid).get();
    final matches = await _firestore
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .where('userId', isEqualTo: user.uid)
        .limit(1)
        .get();
    final reference = matches.docs.isEmpty
        ? _firestore.collection('reviews').doc()
        : matches.docs.first.reference;
    final review = ReviewModel(
      reviewId: reference.id,
      productId: productId,
      userId: user.uid,
      userName:
          profile.data()?['userName'] as String? ?? user.displayName ?? 'User',
      rating: rating,
      comment: comment.trim(),
      createdAt: Timestamp.now(),
    );
    await reference.set(review.toMap());
    notifyListeners();
  }

  Future<void> deleteReview(String reviewId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Please sign in first.');
    final reference = _firestore.collection('reviews').doc(reviewId);
    final snapshot = await reference.get();
    if (!snapshot.exists) throw StateError('Review not found.');
    if (snapshot.data()?['userId'] != user.uid) {
      throw StateError('You can only delete your own reviews.');
    }

    await reference.delete();
    notifyListeners();
  }

  Future<void> adminDeleteReview(String reviewId) async {
    await _firestore.collection('reviews').doc(reviewId).delete();
    notifyListeners();
  }

  Future<double> averageRating(String productId) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .get();
    if (snapshot.docs.isEmpty) return 0;
    final total = snapshot.docs.fold<int>(
      0,
      (sum, review) => sum + ((review.data()['rating'] as num?)?.toInt() ?? 0),
    );
    return total / snapshot.docs.length;
  }
}
