import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class FriendRepositoryImpl implements FriendRepository {
  final FirebaseFirestore firestore;

  FriendRepositoryImpl(this.firestore);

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

    await firestore.collection('users').doc(senderId).update({
      'friends': FieldValue.arrayUnion([receiverId]),
    });
    await firestore.collection('users').doc(receiverId).update({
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
    final userDoc = await firestore.collection('users').doc(userId).get();
    final data = userDoc.data();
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
    await firestore.collection('users').doc(userId).update({
      'friends': FieldValue.arrayRemove([friendId])
    });
    await firestore.collection('users').doc(friendId).update({
      'friends': FieldValue.arrayRemove([userId])
    });
  }
}
