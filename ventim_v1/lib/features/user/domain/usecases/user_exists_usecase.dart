import 'package:cloud_firestore/cloud_firestore.dart';

class UserExistsUseCase {
  final FirebaseFirestore firestore;

  UserExistsUseCase(this.firestore);

  Future<bool> call(String userId) async {
    final regDoc = await firestore.collection('regular_user').doc(userId).get();
    if (regDoc.exists) return true;

    final offDoc = await firestore.collection('official_user').doc(userId).get();
    return offDoc.exists;
  }
}
