import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserFirestoreService {
  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> createUserProfile({
    String? uid,
    String? email,
    required String name,
    required int age,
    String description = '',
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    final resolvedUid = uid ?? currentUser?.uid;
    final resolvedEmail = email ?? currentUser?.email;

    if (resolvedUid == null) throw Exception("Kein Benutzer-UID verfügbar");

    await firestore.collection('users').doc(resolvedUid).set({
      'id': resolvedUid,
      'email': resolvedEmail,
      'name': name,
      'age': age,
      'description': description,
      'verified': false,
      'profileImage': '',
      'links': [],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveUser(Map<String, dynamic> data, String uid) async {
    await firestore.collection('users').doc(uid).set(data);
  }

  Future<bool> userExists(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    return doc.exists;
  }

  // Future<void> createUserProfileWithId({
  //   required String uid,
  //   required String? email,
  //   required String name,
  //   required int age,
  //   String description = '',
  // }) async {
  //   try {
  //     await firestore.collection('users').doc(uid).set({
  //       'id': uid,
  //       'email': email,
  //       'name': name,
  //       'age': age,
  //       'description': description,
  //       'verified': false,
  //       'profileImage': '',
  //       'links': [],
  //       'createdAt': FieldValue.serverTimestamp(),
  //     });
  //   } catch (e) {
  //     print('🔥 Fehler beim Speichern des Benutzerprofils: $e');
  //     rethrow;
  //   }
  // }
}
