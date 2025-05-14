import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/friends/domain/entities/friend_entity.dart';

class FriendModel extends FriendEntity {
  const FriendModel({
    required super.friendId,
    required super.since,
  });

  factory FriendModel.fromMap(Map<String, dynamic> map) {
    return FriendModel(
      friendId: map['friendId'] as String,
      since: (map['since'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'friendId': friendId,
      'since': Timestamp.fromDate(since),
    };
  }
}
