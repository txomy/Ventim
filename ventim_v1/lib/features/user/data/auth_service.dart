import 'package:firebase_auth/firebase_auth.dart';
import 'user_firestore_service.dart';

class AuthService {
  final auth = FirebaseAuth.instance;
  final firestore = UserFirestoreService();

  Future<void> registerUser({
    required String email,
    required String password,
    required String name,
    required int age,
  }) async {
    final cred = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user?.uid;

    if (uid != null) {
      print('✅ User registriert: $uid');

      await firestore.createUserProfile(
        name: name,
        age: age,
        description: '',
      );
    } else {
      throw Exception('Registrierung erfolgreich, aber kein Benutzer-Objekt erhalten.');
    }
  }


  Future<void> login({
    required String email,
    required String password,
  }) async {
    await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    await auth.signOut();
  }
}
