import 'package:firebase_auth/firebase_auth.dart';

class LoginUseCase {
  final FirebaseAuth auth;

  LoginUseCase(this.auth);

  Future<UserCredential> call({
    required String email,
    required String password,
  }) async {
    return await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
