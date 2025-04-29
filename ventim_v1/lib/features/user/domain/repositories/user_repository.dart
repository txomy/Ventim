import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';

abstract class UserRepository {
  Future<void> createUser(UserEntity user);
  Future<bool> isUsernameAvailable(String username);
  Future<void> updateUsername(String userId, String username);
}