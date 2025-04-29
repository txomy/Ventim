import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:ventim_v1/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ventim_v1/features/user/presentation/widgets/google_signin_button_web.dart';
import 'package:ventim_v1/features/user/domain/entities/regular_user_entity.dart';
import 'package:ventim_v1/features/user/domain/usecases/create_user_usecase.dart';
import 'package:ventim_v1/features/user/domain/usecases/user_exists_usecase.dart';
import 'package:ventim_v1/features/user/data/repositories/user_repository_impl.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool isRegistering = false;

  Future<void> submit() async {
    final authController = Provider.of<AuthController>(context, listen: false);

    try {
      if (isRegistering) {
        await authController.register(
          email: email.text.trim(),
          password: password.text.trim(),
        );

        // ➤ Weiterleitung zum Setup Username Screen
        if (mounted) context.go('/setupUsername');
      } else {
        await authController.login(
          email: email.text.trim(),
          password: password.text.trim(),
        );

        if (mounted) context.go('/home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Fehler: ${e.toString()}")),
      );
    }
  }

  Future<void> loginWithGoogleMobile() async {
    // TODO: GoogleSignInUseCase später über AuthController bauen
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
                    kIsWeb
                        ? GoogleSignInButtonWeb(
                            onSignInSuccess: (user) async {
                              final isNew = await handleGoogleUser(user);
                              if (!mounted) return;
                              if (isNew) {
                                context.go('/setupUsername');
                              } else {
                                context.go('/home');
                              }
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

  // Gibt `true` zurück, wenn Nutzer neu angelegt wurde.
  Future<bool> handleGoogleUser(User user) async {
    final firestore = FirebaseFirestore.instance;

    final userExistsUseCase = UserExistsUseCase(firestore);
    final exists = await userExistsUseCase(user.uid);

    if (!exists) {
      final newUser = RegularUserEntity(
      id: user.uid,
      username: user.displayName ?? 'unbekannt',
      firstName: '', // kann später vom User gesetzt werden
      lastName: '',  // kann später vom User gesetzt werden
      age: 0,
      verified: false,
      description: '',
      profileImage: user.photoURL ?? '',
      links: [],
      friends: [],
    );


      final createUserUseCase = CreateUserUseCase(UserRepositoryImpl(firestore));
      await createUserUseCase(newUser);
      return true;
    }

    return false;
  }
}
