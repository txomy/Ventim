import '../repositories/user_repository.dart';

class UpdateUsernameUseCase {
  final UserRepository repository;

  UpdateUsernameUseCase(this.repository);

  Future<void> call(String userId, String username) {
    return repository.updateUsername(userId, username);
  }
}
