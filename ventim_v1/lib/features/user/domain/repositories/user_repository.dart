import 'dart:typed_data';
import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<void> createUser(UserEntity user);
  Future<bool> isUsernameAvailable(String username);
  Future<void> updateUsername(String userId, String username);
  Future<String> uploadProfileImage(String userId, Uint8List imageBytes);
  Future<void> updateProfileImageUrl(String userId, String imageUrl); // NEU
}
