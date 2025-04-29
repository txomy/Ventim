enum FriendRequestStatus { pending, accepted, rejected }

class FriendRequestEntity {
  final String id;
  final String senderId;
  final String receiverId;
  final FriendRequestStatus status;

  FriendRequestEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
  });
}
