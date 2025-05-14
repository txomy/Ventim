import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class GetFriendsUseCase {
  final FriendRepository repository;

  GetFriendsUseCase(this.repository);

  Future<List<String>> call(String userId) {
    return repository.getFriends(userId);
  }
}
