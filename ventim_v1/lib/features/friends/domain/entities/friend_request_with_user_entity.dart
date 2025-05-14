import 'package:ventim_v1/features/friends/domain/entities/friend_request_entity.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';

class FriendRequestWithUserEntity {
  final String requestId;
  final FriendRequestEntity request;
  final UserEntity sender;

  FriendRequestWithUserEntity({
    required this.requestId,
    required this.request,
    required this.sender,
  });
}
