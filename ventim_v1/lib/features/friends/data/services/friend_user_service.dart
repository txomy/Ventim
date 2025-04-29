import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/user/data/models/user_model.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';

class FriendUserService {
  final FirebaseFirestore firestore;

  FriendUserService(this.firestore);

  Future<UserEntity?> getUserById(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();
    if (!doc.exists) return null;

    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Future<List<UserEntity>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return [];

    final snapshots = await firestore
        .collection('users')
        .where(FieldPath.documentId, whereIn: userIds)
        .get();

    return snapshots.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
  }
}
