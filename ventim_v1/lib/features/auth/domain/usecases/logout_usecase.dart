import 'package:firebase_auth/firebase_auth.dart';

class LogoutUseCase {
  final FirebaseAuth auth;

  LogoutUseCase(this.auth);

  Future<void> call() async {
    await auth.signOut();
  }
}
