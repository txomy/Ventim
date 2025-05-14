import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';
import 'package:ventim_v1/features/friends/data/services/friend_user_service.dart';

class GetFriendUsersUseCase {
  final FriendRepository friendRepository;
  final FriendUserService friendUserService;

  GetFriendUsersUseCase({
    required this.friendRepository,
    required this.friendUserService,
  });

  Future<List<UserEntity>> call(String userId) async {
    final friendIds = await friendRepository.getFriends(userId);
    return await friendUserService.getUsersByIds(friendIds);
  }
}
