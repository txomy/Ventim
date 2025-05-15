import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/friends/domain/entities/friend_entity.dart';
import 'package:ventim_v1/features/friends/data/models/friend_model.dart';
import 'package:ventim_v1/features/friends/domain/entities/friend_request_entity.dart';
import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';
import 'package:ventim_v1/features/friends/data/models/friend_request_model.dart' as model;

class FriendRepositoryImpl implements FriendRepository {
  final FirebaseFirestore firestore;

  FriendRepositoryImpl(this.firestore);

  @override
  Future<void> sendFriendRequest(String senderId, String receiverId) async {
    if (senderId == receiverId) {
      throw Exception('Du kannst dir selbst keine Freundschaftsanfrage senden.');
    }
    // 🔒 1. Check: Schon befreundet?
    final existingFriendDoc = await firestore
        .collection('user_friends')
        .doc(senderId)
        .collection('friends')
        .doc(receiverId)
        .get();

    if (existingFriendDoc.exists) {
      throw Exception('Ihr seid bereits befreundet.');
    }

    // 🔍 2. Check: Gibt es eine Anfrage vom Sender zum Empfänger?
    final outgoing = await firestore
        .collection('friend_requests')
        .where('senderId', isEqualTo: senderId)
        .where('receiverId', isEqualTo: receiverId)
        .get();

    if (outgoing.docs.isNotEmpty) {
      final doc = outgoing.docs.first;
      final status = doc['status'];

      if (status == 'pending') {
        throw Exception('Du hast bereits eine ausstehende Anfrage gesendet.');
      }

      if (status == 'rejected') {
        // ✏️ Update alte Anfrage auf "pending"
        await doc.reference.update({
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
        return;
      }
    }

    // 🔁 3. Check: Gibt es eine GEGENANFRAGE vom Empfänger zum Sender?
    final incoming = await firestore
        .collection('friend_requests')
        .where('senderId', isEqualTo: receiverId)
        .where('receiverId', isEqualTo: senderId)
        .where('status', isEqualTo: 'pending')
        .get();

    if (incoming.docs.isNotEmpty) {
      // 🤝 Auto-Freundschaft
      await firestore
          .collection('user_friends')
          .doc(senderId)
          .collection('friends')
          .doc(receiverId)
          .set({'createdAt': FieldValue.serverTimestamp()});

      await firestore
          .collection('user_friends')
          .doc(receiverId)
          .collection('friends')
          .doc(senderId)
          .set({'createdAt': FieldValue.serverTimestamp()});

      // ✏️ Beide Anfragen (falls vorhanden) auf "accepted"
      for (final doc in incoming.docs) {
        await doc.reference.update({'status': 'accepted'});
      }
      return;
    }

    // 🆕 4. Neue Anfrage anlegen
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

    final now = DateTime.now();

    // Neue bidirektionale Speicherung über eigene Collection
    await addFriend(senderId, FriendEntity(id: receiverId, createdAt: now));
    await addFriend(receiverId, FriendEntity(id: senderId, createdAt: now));

    // Status aktualisieren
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
    final snapshot = await firestore
        .collection('user_friends')
        .doc(userId)
        .collection('friends')
        .get();

    return snapshot.docs
        .map((doc) => doc.id)
        .toList();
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
    final userFriendDoc = firestore
        .collection('user_friends')
        .doc(userId)
        .collection('friends')
        .doc(friendId);

    final friendUserDoc = firestore
        .collection('user_friends')
        .doc(friendId)
        .collection('friends')
        .doc(userId);

    await Future.wait([
      userFriendDoc.delete(),
      friendUserDoc.delete(),
    ]);
  }

 @override
  Future<void> addFriend(String userId, FriendEntity friend) async {
    final model = FriendModel(
      id: friend.id,
      createdAt: friend.createdAt,
    );

    await firestore
        .collection('user_friends')
        .doc(userId)
        .collection('friends')
        .doc(friend.id)
        .set(model.toMap());
  }


 @override
  Future<FriendRequestEntity?> getFriendRequestById(String requestId) async {
    final doc = await firestore.collection('friend_requests').doc(requestId).get();
    if (!doc.exists) return null;

    final data = doc.data();
    if (data == null) return null;

    return model.FriendRequestModel.fromMap(data, doc.id);
  }
}
