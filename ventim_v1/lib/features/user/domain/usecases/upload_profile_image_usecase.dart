import 'dart:typed_data';
import '../repositories/user_repository.dart';

class UploadProfileImageUseCase {
  final UserRepository repository;

  UploadProfileImageUseCase(this.repository);

  Future<String> call(String userId, Uint8List imageBytes) {
    return repository.uploadProfileImage(userId, imageBytes);
  }
}
