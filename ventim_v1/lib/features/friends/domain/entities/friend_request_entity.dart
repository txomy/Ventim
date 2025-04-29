import 'package:cloud_firestore/cloud_firestore.dart';

enum FriendRequestStatus { pending, accepted, rejected }

class FriendRequestEntity {
  final String id;
  final String senderId;
  final String receiverId;
  final FriendRequestStatus status;
  final DateTime? createdAt;

  FriendRequestEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    this.createdAt,
  });

  factory FriendRequestEntity.fromMap(Map<String, dynamic> map, String id) {
    return FriendRequestEntity(
      id: id,
      senderId: map['senderId'],
      receiverId: map['receiverId'],
      status: FriendRequestStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => FriendRequestStatus.pending,
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
