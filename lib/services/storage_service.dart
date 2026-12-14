import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  static Future<String> uploadFile({
    required XFile file,
    required String path,
  }) async {
    final reference = FirebaseStorage.instance.ref().child(path);
    final snapshot = await reference.putData(await file.readAsBytes());
    return snapshot.ref.getDownloadURL();
  }
}
