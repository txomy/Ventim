import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class AcceptFriendRequestUseCase {
  final FriendRepository repository;

  AcceptFriendRequestUseCase(this.repository);

  Future<void> call(String requestId) {
    return repository.acceptFriendRequest(requestId);
  }
}
