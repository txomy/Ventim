import 'package:ventim_v1/features/friends/domain/entities/friend_entity.dart';
import 'package:ventim_v1/features/friends/domain/entities/friend_request_entity.dart';

abstract class FriendRepository {
  Future<void> sendFriendRequest(String senderId, String receiverId);
  Future<void> acceptFriendRequest(String requestId);
  Future<void> rejectFriendRequest(String requestId);
  Future<List<String>> getFriends(String userId);
  Future<FriendRequestEntity?> getFriendRequestById(String requestId);
  Future<List<String>> getIncomingRequests(String userId);
  Future<void> removeFriend(String userId, String friendId);
  Future<void> addFriend(String userId, FriendEntity friend);
}
