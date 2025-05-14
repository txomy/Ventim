import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/friends/domain/entities/friend_request_entity.dart';

class FriendRequestModel extends FriendRequestEntity {
  FriendRequestModel({
    required String id,
    required String senderId,
    required String receiverId,
    required FriendRequestStatus status,
    DateTime? createdAt,
  }) : super(
          id: id,
          senderId: senderId,
          receiverId: receiverId,
          status: status,
          createdAt: createdAt,
        );

  factory FriendRequestModel.fromMap(Map<String, dynamic> map, String id) {
    return FriendRequestModel(
      id: id,
      senderId: map['senderId'] as String,
      receiverId: map['receiverId'] as String,
      status: FriendRequestStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => FriendRequestStatus.pending,
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'status': status.name,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    };
  }
}
