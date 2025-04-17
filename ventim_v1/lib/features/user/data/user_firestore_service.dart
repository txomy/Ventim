import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserFirestoreService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> createUserProfile({
    required String name,
    required int age,
    String description = '',
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).set({
      'id': user.uid,
      'email': user.email,
      'name': name,
      'age': age,
      'description': description,
      'verified': false,
      'profileImage': '',
      'links': [],
    });
  }
}
