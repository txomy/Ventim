import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/user_repository.dart';

class UploadProfileImageUseCase {
  final UserRepository repository;

  UploadProfileImageUseCase(this.repository);

  Future<void> call(Uint8List imageBytes) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Nicht eingeloggt');

    final imageUrl = await repository.uploadProfileImage(uid, imageBytes);
    await repository.updateProfileImageUrl(uid, imageUrl);
  }
}
