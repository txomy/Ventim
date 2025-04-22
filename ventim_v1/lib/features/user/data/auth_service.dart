import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'user_firestore_service.dart';

class AuthService {
  final auth = FirebaseAuth.instance;
  final firestore = UserFirestoreService();

  final googleSignIn = GoogleSignIn(
    clientId: kIsWeb
        ? '547599211902-vg2ltgukub9atleomh6rk8s1p7jipq10.apps.googleusercontent.com'
        : null,
  );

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

    final user = cred.user;
    if (user == null) {
      throw Exception('Registrierung erfolgreich, aber kein Benutzer-Objekt erhalten.');
    }

    await firestore.createUserProfileWithId(
      uid: user.uid,
      email: user.email,
      name: name,
      age: age,
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() async {
    await auth.signOut();
  }

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      await signInWithGoogleWeb();
    } else {
      await signInWithGoogleMobile();
    }
  }

  Future<void> signInWithGoogleMobile() async {
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google-Anmeldung abgebrochen');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await auth.signInWithCredential(credential);
    await ensureFirestoreUser(userCredential.user);
  }

  Future<void> signInWithGoogleWeb() async {
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google-Login abgebrochen');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await auth.signInWithCredential(credential);
    await ensureFirestoreUser(userCredential.user);
  }

  Future<void> ensureFirestoreUser(User? user) async {
    if (user == null) return;

    final exists = await firestore.userExists(user.uid);
    if (!exists) {
      await firestore.createUserProfileWithId(
        uid: user.uid,
        email: user.email,
        name: user.displayName ?? 'Unbekannt',
        age: 0,
      );
    }
  }
}
