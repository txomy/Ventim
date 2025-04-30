import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/user/data/models/user_model.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';

class FriendUserService {
  final FirebaseFirestore firestore;

  FriendUserService(this.firestore);

  Future<UserEntity?> getUserById(String userId) async {
    final regularDoc = await firestore.collection('regular_user').doc(userId).get();
    if (regularDoc.exists) {
      return UserModel.fromMap(regularDoc.data()!, regularDoc.id);
    }

    final officialDoc = await firestore.collection('official_user').doc(userId).get();
    if (officialDoc.exists) {
      return UserModel.fromMap(officialDoc.data()!, officialDoc.id);
    }

    return null;
  }

  Future<List<UserEntity>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return [];

    // Firestore erlaubt max. 10 IDs pro 'whereIn'
    const chunkSize = 10;
    final List<UserEntity> results = [];

    for (var i = 0; i < userIds.length; i += chunkSize) {
      final chunk = userIds.sublist(i, i + chunkSize > userIds.length ? userIds.length : i + chunkSize);

      final regularSnapshot = await firestore
          .collection('regular_user')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();

      final officialSnapshot = await firestore
          .collection('official_user')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();

      results.addAll(regularSnapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)));
      results.addAll(officialSnapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)));
    }

    return results;
  }
}
