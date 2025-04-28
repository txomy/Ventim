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

    // Löschen: Auth + Firestore
    try {
      // 1. Firestore-Daten löschen
      await firestore.collection('users').doc(uid).delete();

      // 2. Auth-User löschen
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
