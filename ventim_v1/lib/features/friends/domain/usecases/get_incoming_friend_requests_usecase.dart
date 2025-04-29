import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class GetIncomingFriendRequestsUseCase {
  final FriendRepository repository;

  GetIncomingFriendRequestsUseCase(this.repository);

  Future<List<String>> call(String userId) {
    return repository.getIncomingRequests(userId);
  }
}
