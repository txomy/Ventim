import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DeleteUserUseCase {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  DeleteUserUseCase({
    required this.auth,
    required this.firestore,
  });

  Future<void> call() async {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception("Kein angemeldeter Benutzer gefunden");
    }

    final uid = user.uid;

    try {
      // 1. Firestore-Dokument löschen (aus der richtigen Collection)
      final regularRef = firestore.collection('regular_user').doc(uid);
      final officialRef = firestore.collection('official_user').doc(uid);

      final regularDoc = await regularRef.get();
      final docRefToDelete = regularDoc.exists ? regularRef : officialRef;

      await docRefToDelete.delete();

      // 2. Firebase Auth-User löschen
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw Exception("Bitte logge dich neu ein, bevor du dein Konto löschen kannst.");
      } else {
        rethrow;
      }
    }
  }
}
