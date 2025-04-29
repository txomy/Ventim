import 'package:ventim_v1/features/user/domain/repositories/user_repository.dart';

class CheckUsernameAvailableUseCase {
  final UserRepository repository;

  CheckUsernameAvailableUseCase(this.repository);

  Future<bool> call(String username) {
    return repository.isUsernameAvailable(username);
  }
}
