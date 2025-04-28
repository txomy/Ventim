import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';
import 'package:ventim_v1/features/user/domain/repositories/user_repository.dart';

class CreateUserUseCase {
  final UserRepository repository;

  CreateUserUseCase(this.repository);

  Future<void> call(UserEntity user) async {
    await repository.createUser(user);
  }
}
