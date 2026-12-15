import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:wearme/models/comment_model.dart';
import 'package:wearme/models/post_model.dart';

class PostsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<PostModel>> get postsStream => _firestore
      .collection('posts')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(PostModel.fromDoc).toList(growable: false),
      );

  Stream<List<PostModel>> get allPostsStream => postsStream;

  Stream<List<CommentModel>> get allCommentsStream => _firestore
      .collection('comments')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(CommentModel.fromDoc).toList(growable: false),
      );

  Future<String> addPost({
    required String text,
    String? imageUrl,
  }) async {
    final user = _requireUser();
    if (text.trim().isEmpty && (imageUrl?.trim().isEmpty ?? true)) {
      throw StateError('Add text or an image before posting.');
    }
    final postRef = _firestore.collection('posts').doc();
    final resolvedImageUrl = imageUrl?.trim() ?? '';
    if (resolvedImageUrl.isNotEmpty) _validateImageUrl(resolvedImageUrl);
    final profile = await _profileFor(user);
    final post = PostModel(
      postId: postRef.id,
      userId: user.uid,
      userName: profile.$1,
      userImage: profile.$2,
      text: text.trim(),
      imageUrl: resolvedImageUrl,
      createdAt: Timestamp.now(),
    );
    await postRef.set(post.toMap());
    notifyListeners();
    return postRef.id;
  }

  Future<void> updatePost({
    required String postId,
    required String text,
    String? imageUrl,
  }) async {
    final user = _requireUser();
    if (text.trim().isEmpty &&
        (imageUrl?.trim().isEmpty ?? true)) {
      throw StateError('Add text or an image before saving.');
    }
    final postRef = _firestore.collection('posts').doc(postId);
    final snapshot = await postRef.get();
    if (!snapshot.exists) throw StateError('Post not found.');
    final current = PostModel.fromDoc(snapshot);
    if (current.userId != user.uid) {
      throw StateError('You can only edit your own posts.');
    }

    final resolvedImageUrl = imageUrl?.trim() ?? '';
    if (resolvedImageUrl.isNotEmpty) _validateImageUrl(resolvedImageUrl);
    await postRef.update({'text': text.trim(), 'imageUrl': resolvedImageUrl});
    notifyListeners();
  }

  Future<void> deletePost(String postId) async {
    final user = _requireUser();
    final postRef = _firestore.collection('posts').doc(postId);
    final post = await postRef.get();
    if (!post.exists) throw StateError('Post not found.');
    if (post.data()?['userId'] != user.uid) {
      throw StateError('You can only delete your own posts.');
    }

    final comments = await _firestore
        .collection('comments')
        .where('postId', isEqualTo: postId)
        .get();
    if (comments.docs.isEmpty) {
      await postRef.delete();
    } else {
      for (var start = 0; start < comments.docs.length; start += 400) {
        final batch = _firestore.batch();
        final end = (start + 400).clamp(0, comments.docs.length).toInt();
        for (final comment in comments.docs.sublist(start, end)) {
          batch.delete(comment.reference);
        }
        await batch.commit();
      }
      await postRef.delete();
    }
    notifyListeners();
  }

  Future<void> adminDeletePost(String postId) async {
    final postRef = _firestore.collection('posts').doc(postId);
    final postSnapshot = await postRef.get();
    final imageUrl = postSnapshot.data()?['imageUrl'] as String?;
    final comments = await _firestore
        .collection('comments')
        .where('postId', isEqualTo: postId)
        .get();

    var start = 0;
    while (comments.docs.length - start > 400) {
      final batch = _firestore.batch();
      final end = start + 400;
      for (final comment in comments.docs.sublist(start, end)) {
        batch.delete(comment.reference);
      }
      await batch.commit();
      start = end;
    }

    final batch = _firestore.batch();
    for (final comment in comments.docs.sublist(start)) {
      batch.delete(comment.reference);
    }
    batch.delete(postRef);
    await batch.commit();

    final uri = Uri.tryParse(imageUrl ?? '');
    if (uri?.host == 'firebasestorage.googleapis.com') {
      try {
        await FirebaseStorage.instance.refFromURL(imageUrl!).delete();
      } catch (_) {
        // Storage cleanup is best-effort after the Firestore deletion.
      }
    }
    notifyListeners();
  }

  Future<void> adminDeleteComment(String commentId) async {
    await _firestore.collection('comments').doc(commentId).delete();
    notifyListeners();
  }

  Stream<List<CommentModel>> commentsStream(String postId) => _firestore
      .collection('comments')
      .where('postId', isEqualTo: postId)
      .orderBy('createdAt')
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(CommentModel.fromDoc).toList(growable: false),
      );

  Future<void> addComment({
    required String postId,
    required String text,
  }) async {
    final user = _requireUser();
    if (text.trim().isEmpty) throw StateError('Write a comment first.');
    final post = await _firestore.collection('posts').doc(postId).get();
    if (!post.exists) throw StateError('Post not found.');
    final profile = await _profileFor(user);
    final commentRef = _firestore.collection('comments').doc();
    final comment = CommentModel(
      commentId: commentRef.id,
      postId: postId,
      userId: user.uid,
      userName: profile.$1,
      text: text.trim(),
      createdAt: Timestamp.now(),
    );
    await commentRef.set(comment.toMap());
    notifyListeners();
  }

  Future<void> deleteComment(String commentId) async {
    final user = _requireUser();
    final reference = _firestore.collection('comments').doc(commentId);
    final snapshot = await reference.get();
    if (!snapshot.exists) throw StateError('Comment not found.');
    if (snapshot.data()?['userId'] != user.uid) {
      throw StateError('You can only delete your own comments.');
    }
    await reference.delete();
    notifyListeners();
  }

  User _requireUser() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Please sign in first.');
    return user;
  }

  Future<(String, String)> _profileFor(User user) async {
    final snapshot =
        await _firestore.collection('users').doc(user.uid).get();
    return (
      snapshot.data()?['userName'] as String? ?? user.displayName ?? 'User',
      snapshot.data()?['userImage'] as String? ?? '',
    );
  }

  void _validateImageUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const FormatException('Image URL must start with http or https.');
    }
  }
}
