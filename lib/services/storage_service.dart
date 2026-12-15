import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

const _storageUnavailableMessage =
    'Image upload is not available right now. You can continue without an '
    'image or paste an image URL.';

class StorageService {
  static Future<String> uploadFile({
    required XFile file,
    required String path,
    String contentType = 'image/jpeg',
  }) async {
    try {
      final reference = FirebaseStorage.instance.ref().child(path);
      final snapshot = await reference.putData(
        await file.readAsBytes(),
        SettableMetadata(contentType: contentType),
      );
      return await snapshot.ref.getDownloadURL();
    } on FirebaseException {
      throw StorageUnavailableException(
        _storageUnavailableMessage,
      );
    } on Exception {
      throw StorageUnavailableException(
        _storageUnavailableMessage,
      );
    }
  }
}

class StorageUnavailableException implements Exception {
  const StorageUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}
