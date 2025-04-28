import 'package:cloud_firestore/cloud_firestore.dart';

class UserExistsUseCase {
  final FirebaseFirestore firestore;

  UserExistsUseCase(this.firestore);

  Future<bool> call(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();
    return doc.exists;
  }
}
