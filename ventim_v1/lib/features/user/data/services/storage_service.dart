import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final _storage = FirebaseStorage.instance;

  Future<String> uploadProfileImage(String userId, Uint8List data) async {
    final ref = _storage.ref().child('profile_images/$userId.jpg');
    await ref.putData(data);
    return await ref.getDownloadURL();
  }
}
