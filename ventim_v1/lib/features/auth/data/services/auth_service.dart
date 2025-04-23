import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:ventim_v1/features/user/data/services/user_firestore_service.dart';
import 'package:ventim_v1/features/user/domain/entities/regular_user_entity.dart';
import 'package:ventim_v1/features/user/data/models/user_model.dart';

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

    final newUser = RegularUserEntity(
      id: user.uid,
      name: name,
      age: age,
      verified: age >= 18,
      description: '',
      profileImage: '',
      links: [],
      friends: [],
    );

    await firestore.saveUser(UserModel.toMap(newUser), user.uid);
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
      final newUser = RegularUserEntity(
        id: user.uid,
        name: user.displayName ?? 'Unbekannt',
        age: 0,
        verified: false,
        description: '',
        profileImage: user.photoURL ?? '',
        links: [],
        friends: [],
      );

      await firestore.saveUser(UserModel.toMap(newUser), user.uid);
    }
  }
}
