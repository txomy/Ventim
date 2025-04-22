import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserFirestoreService {
  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> createUserProfile({
    required String name,
    required int age,
    String description = '',
  }) async {
    final user = auth.currentUser;
    if (user == null) return;

    // if (name.trim().isEmpty || age <= 0) {
    //   throw Exception('Ungültige Profildaten');
    // }

    try {
      await firestore.collection('users').doc(user.uid).set({
        'id': user.uid,
        'email': user.email,
        'name': name,
        'age': age,
        'description': description,
        'verified': false,
        'profileImage': '',
        'links': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('🔥 Fehler beim Speichern des Benutzerprofils: $e');
      rethrow;
    }
  }
  Future<bool> userExists(String uid) async {
  final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
  return doc.exists;
}
}
