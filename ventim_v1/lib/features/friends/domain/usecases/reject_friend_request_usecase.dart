import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class RejectFriendRequestUseCase {
  final FriendRepository repository;

  RejectFriendRequestUseCase(this.repository);

  Future<void> call(String requestId) {
    return repository.rejectFriendRequest(requestId);
  }
}
