import 'package:universal_io/io.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;

final imageUploadServiceProvider = Provider<ImageUploadService>((ref) {
  return ImageUploadService(FirebaseStorage.instance);
});

class ImageUploadService {
  final FirebaseStorage _storage;

  ImageUploadService(this._storage);

  /// Uploads an image to Firebase Storage and returns the download URL.
  /// 
  /// [file] is the image file to upload.
  /// [pathPrefix] is the directory path in storage (e.g., 'profile_photos').
  /// [fileName] is the name of the file (optional, defaults to timestamp).
  Future<String> uploadImage({
    required File file,
    required String pathPrefix,
    String? fileName,
  }) async {
    try {
      final String name = fileName ?? '${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}';
      final Reference ref = _storage.ref().child('$pathPrefix/$name');
      
      final UploadTask uploadTask = ref.putFile(file);
      final TaskSnapshot snapshot = await uploadTask;
      
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Deletes an image from Firebase Storage.
  Future<void> deleteImage(String imageUrl) async {
    try {
      final Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // Ignore if image not found or already deleted
      debugPrint('Error deleting image: $e');
    }
  }
}
