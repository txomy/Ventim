import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ventim_v1/features/auth/data/services/auth_service.dart';
import 'package:flutter/foundation.dart';
import 'package:ventim_v1/features/user/presentation/widgets/google_signin_button_web.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final age = TextEditingController();
  bool isRegistering = false;

  final authService = AuthService();

  Future<void> submit() async {
    try {
      if (isRegistering) {
        await authService.registerUser(
          email: email.text.trim(),
          password: password.text.trim(),
          name: name.text.trim(),
          age: int.tryParse(age.text.trim()) ?? 0,
        );
      } else {
        await authService.login(
          email: email.text.trim(),
          password: password.text.trim(),
        );
      }

     if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/home');
      });
    }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Fehler: ${e.toString()}")),
      );
    }
  }

  Future<void> loginWithGoogleMobile() async {
    try {
      await authService.signInWithGoogle();
      if (mounted) context.go('/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google-Login fehlgeschlagen: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isRegistering ? "Registrieren" : "Login")),
      body: Padding(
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

              // 🔁 Google Login Web/Mobile getrennt
              kIsWeb
                  ? GoogleSignInButtonWeb(
                      onSuccess: () {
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
}
