import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final auth = FirebaseAuth.instance;

  final googleSignIn = GoogleSignIn(
    clientId: kIsWeb
        ? '547599211902-vg2ltgukub9atleomh6rk8s1p7jipq10.apps.googleusercontent.com'
        : null,
  );

  Future<UserCredential> registerUser({
    required String email,
    required String password,
  }) async {
    return await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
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

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      return await signInWithGoogleWeb();
    } else {
      return await signInWithGoogleMobile();
    }
  }

  Future<UserCredential> signInWithGoogleMobile() async {
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google-Anmeldung abgebrochen');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await auth.signInWithCredential(credential);
  }

  Future<UserCredential> signInWithGoogleWeb() async {
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google-Login abgebrochen');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await auth.signInWithCredential(credential);
  }
}
