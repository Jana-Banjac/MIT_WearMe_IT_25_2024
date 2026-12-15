import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wearme/models/user_model.dart';
import 'package:wearme/services/storage_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;
  String? _imageUploadWarning;

  UserModel? get getUserModel => _userModel;
  bool get isAdmin => _userModel?.isAdmin ?? false;
  bool get isBlocked => _userModel?.isBlocked ?? false;
  bool get isLoggedIn =>
      Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get imageUploadWarning => _imageUploadWarning;

  Future<void> fetchUserInfo() async {
    if (!isLoggedIn) {
      clear();
      return;
    }
    final uid = FirebaseAuth.instance.currentUser!.uid;
    _isLoading = true;
    _error = null;
    _imageUploadWarning = null;
    notifyListeners();
    try {
      final document =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!document.exists) {
        throw StateError('The user profile does not exist in Firestore.');
      }
      _userModel = UserModel.fromDoc(document);
    } on FirebaseException catch (error) {
      _error = error.message ?? error.code;
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserInfo({
    required String name,
    XFile? imageFile,
    String? imageUrl,
    bool removeImage = false,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to update your profile.');
    }

    final currentModel = _userModel;
    if (currentModel == null) {
      throw StateError('Load the user profile before editing it.');
    }

    _isLoading = true;
    _error = null;
    _imageUploadWarning = null;
    notifyListeners();
    try {
      var resolvedImageUrl = removeImage ? '' : currentModel.userImage;
      if (imageUrl != null && imageUrl.trim().isNotEmpty) {
        resolvedImageUrl = imageUrl.trim();
      } else if (imageFile != null) {
        try {
          resolvedImageUrl = await StorageService.uploadFile(
            file: imageFile,
            path: 'userImages/${user.uid}.jpg',
          );
        } on StorageUnavailableException catch (error) {
          resolvedImageUrl = currentModel.userImage;
          _imageUploadWarning = error.message;
        }
      }
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'userName': name.trim(),
        'userImage': resolvedImageUrl,
      });
      await user.updateDisplayName(name.trim());
      _userModel = currentModel.copyWith(
        userName: name.trim(),
        userImage: resolvedImageUrl,
      );
    } on FirebaseException catch (error) {
      _error = error.message ?? error.code;
      rethrow;
    } catch (error) {
      _error = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserAddress(String address) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to update your address.');
    }
    final currentModel = _userModel;
    if (currentModel == null) {
      throw StateError('Load the user profile before editing it.');
    }
    final value = address.trim();
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {'userAddress': value},
      );
      _userModel = currentModel.copyWith(userAddress: value);
    } on FirebaseException catch (error) {
      _error = error.message ?? error.code;
      rethrow;
    } catch (error) {
      _error = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _userModel = null;
    _error = null;
    _imageUploadWarning = null;
    _isLoading = false;
    notifyListeners();
  }
}
