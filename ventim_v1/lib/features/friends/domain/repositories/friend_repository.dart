abstract class FriendRepository {
  Future<void> sendFriendRequest(String senderId, String receiverId);
  Future<void> acceptFriendRequest(String requestId);
  Future<void> rejectFriendRequest(String requestId);
  Future<List<String>> getFriends(String userId);
  Future<List<String>> getIncomingRequests(String userId);
  Future<void> removeFriend(String userId, String friendId);
}
