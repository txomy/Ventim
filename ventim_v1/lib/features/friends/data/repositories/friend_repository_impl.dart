import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class FriendRepositoryImpl implements FriendRepository {
  final FirebaseFirestore firestore;

  FriendRepositoryImpl(this.firestore);

  Future<DocumentReference<Map<String, dynamic>>> _getUserRef(String userId) async {
    final regularRef = firestore.collection('regular_user').doc(userId);
    final regularDoc = await regularRef.get();

    if (regularDoc.exists) return regularRef;

    final officialRef = firestore.collection('official_user').doc(userId);
    final officialDoc = await officialRef.get();

    if (officialDoc.exists) return officialRef;

    throw Exception('User with ID $userId not found.');
  }

  @override
  Future<void> sendFriendRequest(String senderId, String receiverId) async {
    final existing = await firestore
        .collection('friend_requests')
        .where('senderId', isEqualTo: senderId)
        .where('receiverId', isEqualTo: receiverId)
        .where('status', isEqualTo: 'pending')
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception('Freundschaftsanfrage wurde bereits gesendet.');
    }

    await firestore.collection('friend_requests').add({
      'senderId': senderId,
      'receiverId': receiverId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> acceptFriendRequest(String requestId) async {
    final requestRef = firestore.collection('friend_requests').doc(requestId);
    final snapshot = await requestRef.get();
    final data = snapshot.data();
    if (data == null) return;

    final senderId = data['senderId'];
    final receiverId = data['receiverId'];

    final senderRef = await _getUserRef(senderId);
    final receiverRef = await _getUserRef(receiverId);

    await senderRef.update({
      'friends': FieldValue.arrayUnion([receiverId]),
    });

    await receiverRef.update({
      'friends': FieldValue.arrayUnion([senderId]),
    });

    await requestRef.update({'status': 'accepted'});
  }

  @override
  Future<void> rejectFriendRequest(String requestId) async {
    await firestore.collection('friend_requests').doc(requestId).update({
      'status': 'rejected',
    });
  }

  @override
  Future<List<String>> getFriends(String userId) async {
    final userRef = await _getUserRef(userId);
    final snapshot = await userRef.get();
    final data = snapshot.data();
    if (data == null) return [];
    final friends = data['friends'] as List<dynamic>? ?? [];
    return friends.cast<String>();
  }

  @override
  Future<List<String>> getIncomingRequests(String userId) async {
    final querySnapshot = await firestore
        .collection('friend_requests')
        .where('receiverId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .get();

    return querySnapshot.docs.map((doc) => doc.id).toList();
  }

  @override
  Future<void> removeFriend(String userId, String friendId) async {
    final userRef = await _getUserRef(userId);
    final friendRef = await _getUserRef(friendId);

    await userRef.update({
      'friends': FieldValue.arrayRemove([friendId])
    });

    await friendRef.update({
      'friends': FieldValue.arrayRemove([userId])
    });
  }
}
