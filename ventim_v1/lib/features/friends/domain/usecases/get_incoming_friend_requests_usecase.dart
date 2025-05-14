import 'package:ventim_v1/features/friends/data/services/friend_user_service.dart';
import 'package:ventim_v1/features/friends/domain/entities/friend_request_with_user_entity.dart';
import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class GetIncomingFriendRequestsUseCase {
  final FriendRepository repository;
  final FriendUserService userService;

  GetIncomingFriendRequestsUseCase({
    required this.repository,
    required this.userService,
  });

  Future<List<FriendRequestWithUserEntity>> call(String userId) async {
    final requestIds = await repository.getIncomingRequests(userId);
    final result = <FriendRequestWithUserEntity>[];

    for (final requestId in requestIds) {
      final request = await repository.getFriendRequestById(requestId);
      if (request == null) continue;

      final senderList = await userService.getUsersByIds([request.senderId]);
      if (senderList.isEmpty) continue;

      result.add(FriendRequestWithUserEntity(
        requestId: requestId,
        request: request,
        sender: senderList.first,
      ));
    }

    return result;
  }
}
