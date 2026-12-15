import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:wearme/models/user_model.dart';

class AdminUsersProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<UserModel>> get usersStream => _firestore
      .collection('users')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(UserModel.fromDoc).toList(growable: false),
      );

  List<UserModel> searchUsers(List<UserModel> users, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return users;
    return users
        .where(
          (user) =>
              user.userName.toLowerCase().contains(normalized) ||
              user.userEmail.toLowerCase().contains(normalized),
        )
        .toList(growable: false);
  }

  Future<void> setBlocked(String uid, bool blocked) async {
    _ensureNotSelf(uid, 'block');
    await _firestore.collection('users').doc(uid).update({
      'isBlocked': blocked,
    });
  }

  Future<void> setRole(String uid, String role) async {
    if (role != 'user' && role != 'admin') {
      throw ArgumentError.value(role, 'role', 'Expected user or admin.');
    }
    if (role != 'admin') _ensureNotSelf(uid, 'demote');
    await _firestore.collection('users').doc(uid).update({'userRole': role});
  }

  void _ensureNotSelf(String uid, String action) {
    if (FirebaseAuth.instance.currentUser?.uid == uid) {
      throw StateError('An admin cannot $action themselves.');
    }
  }
}
