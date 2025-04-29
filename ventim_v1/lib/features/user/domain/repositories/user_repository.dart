import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';
import 'dart:typed_data';

abstract class UserRepository {
  Future<void> createUser(UserEntity user);
  Future<bool> isUsernameAvailable(String username);
  Future<void> updateUsername(String userId, String username);
  Future<String> uploadProfileImage(String userId, Uint8List imageBytes);
}