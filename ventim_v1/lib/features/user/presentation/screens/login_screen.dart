import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:ventim_v1/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ventim_v1/features/user/presentation/widgets/google_signin_button_web.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/user/domain/entities/regular_user_entity.dart';
import 'package:ventim_v1/features/user/domain/usecases/create_user_usecase.dart';
import 'package:ventim_v1/features/user/domain/usecases/user_exists_usecase.dart';
import 'package:ventim_v1/features/user/data/repositories/user_repository_impl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final age = TextEditingController();
  bool isRegistering = false;

  Future<void> submit() async {
  final authController = Provider.of<AuthController>(context, listen: false);

  try {
    if (isRegistering) {
      await authController.register(
        email: email.text.trim(),
        password: password.text.trim(),
      );
    } else {
      await authController.login(
        email: email.text.trim(),
        password: password.text.trim(),
      );
    }

    if (mounted) {
      context.go('/home');
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Fehler: ${e.toString()}")),
    );
  }
}


  Future<void> loginWithGoogleMobile() async {
    // TODO später GoogleSignInUseCase in AuthController einbauen
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(title: Text(isRegistering ? "Registrieren" : "Login")),
      body: authController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: email,
                      decoration: const InputDecoration(labelText: "E-Mail"),
                    ),
                    TextField(
                      controller: password,
                      decoration: const InputDecoration(labelText: "Passwort"),
                      obscureText: true,
                    ),
                    if (isRegistering) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: name,
                        decoration: const InputDecoration(labelText: "Name"),
                      ),
                      TextField(
                        controller: age,
                        decoration: const InputDecoration(labelText: "Alter"),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: submit,
                      child: Text(isRegistering ? "Registrieren" : "Einloggen"),
                    ),
                    TextButton(
                      onPressed: () => setState(() => isRegistering = !isRegistering),
                      child: Text(isRegistering
                          ? "Schon registriert?"
                          : "Noch kein Account?"),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 12),

                    // 🔁 Google Login Web/Mobile getrennt (später verbessern)
                    kIsWeb
                        ? GoogleSignInButtonWeb(
                            onSignInSuccess: (user) async {
                              await handleGoogleUser(user);
                              if (mounted) context.go('/home');
                            },
                          )
                        : ElevatedButton.icon(
                            icon: const Icon(Icons.login),
                            label: const Text("Mit Google anmelden"),
                            onPressed: loginWithGoogleMobile,
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> handleGoogleUser(User user) async {
    final firestore = FirebaseFirestore.instance;

    final userExistsUseCase = UserExistsUseCase(firestore);
    final exists = await userExistsUseCase(user.uid);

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

      final createUserUseCase = CreateUserUseCase(UserRepositoryImpl(firestore));
      await createUserUseCase(newUser);
    }
  }
}
