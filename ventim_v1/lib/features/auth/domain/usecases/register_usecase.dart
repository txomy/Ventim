import 'package:firebase_auth/firebase_auth.dart';

class RegisterUseCase {
  final FirebaseAuth auth;

  RegisterUseCase(this.auth);

  Future<UserCredential> call({
    required String email,
    required String password,
  }) async {
    return await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
