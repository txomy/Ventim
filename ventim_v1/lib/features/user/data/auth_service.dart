import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_firestore_service.dart';

class AuthService {
  final auth = FirebaseAuth.instance;
  final firestore = UserFirestoreService();

  // ✅ GoogleSignIn: Web braucht explizite clientId
  final googleSignIn = GoogleSignIn(
    clientId: kIsWeb
        ? '547599211902-vg2ltgukub9atleomh6rk8s1p7jipq10.apps.googleusercontent.com'
        : null,
  );

  // 🔐 Registrierung mit E-Mail/Passwort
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

    if (cred.user == null) {
      throw Exception('Registrierung erfolgreich, aber kein Benutzer-Objekt erhalten.');
    }

    await firestore.createUserProfile(name: name, age: age);
  }

  // 🔐 Login mit E-Mail/Passwort
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // 🔐 Logout
  Future<void> logout() async {
    await auth.signOut();
  }

  // 🔐 Google Sign-In (automatisch je nach Plattform)
  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      await signInWithGoogleWeb();
    } else {
      await signInWithGoogleMobile();
    }
  }

  // 📱 Mobile: Klassisches Google Sign-In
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

  // 🌐 Web: Sign-In mit clientId
  Future<void> signInWithGoogleWeb() async {
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception(
        'Web-Google-Login nicht erfolgreich. Stelle sicher, dass deine Client-ID stimmt.',
      );
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await auth.signInWithCredential(credential);
    await ensureFirestoreUser(userCredential.user);
  }

  // 🧠 Sicherstellen, dass der Firestore-User existiert
  Future<void> ensureFirestoreUser(User? user) async {
    if (user == null) return;

    final exists = await firestore.userExists(user.uid);
    if (!exists) {
      await firestore.createUserProfile(
        name: user.displayName ?? 'Unbekannt',
        age: 0,
        description: '',
      );
    }
  }
}
