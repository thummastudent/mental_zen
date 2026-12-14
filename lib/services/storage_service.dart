import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  FirebaseStorage get _storage => FirebaseStorage.instance;

  Future<String> uploadEntryPhoto({
    required String uid,
    required Uint8List bytes,
    void Function(double progress)? onProgress,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref('users/$uid/entries/$fileName');
    final task = ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    task.snapshotEvents.listen((snap) {
      if (snap.totalBytes > 0 && onProgress != null) {
        onProgress(snap.bytesTransferred / snap.totalBytes);
      }
    });

    final snapshot = await task;
    return snapshot.ref.getDownloadURL();
  }

  Future<void> deletePhotoByUrl(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // ignore if already removed
    }
  }

  Future<void> deleteAllUserPhotos(String uid) async {
    try {
      final listResult = await _storage.ref('users/$uid/entries').listAll();
      for (final item in listResult.items) {
        await item.delete();
      }
    } catch (_) {
      // ignore if folder does not exist
    }
  }
}
