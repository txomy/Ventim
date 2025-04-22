import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _age = TextEditingController();
  bool isRegistering = false;

  final _authService = AuthService(); // 🔐 nur noch über Service

  void _submit() async {
    try {
      if (isRegistering) {
        await _authService.registerUser(
          email: _email.text.trim(),
          password: _password.text.trim(),
          name: _name.text.trim(),
          age: int.tryParse(_age.text.trim()) ?? 0,
        );
      } else {
        await _authService.login(
          email: _email.text.trim(),
          password: _password.text.trim(),
        );
      }

      if (mounted) {
        context.go('/home'); // 🚀 Weiterleiten nach Erfolg
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Fehler: ${e.toString()}")),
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
                controller: _email,
                decoration: const InputDecoration(labelText: "E-Mail"),
              ),
              TextField(
                controller: _password,
                decoration: const InputDecoration(labelText: "Passwort"),
                obscureText: true,
              ),
              if (isRegistering) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: _age,
                  decoration: const InputDecoration(labelText: "Alter"),
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text(isRegistering ? "Registrieren" : "Einloggen"),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => isRegistering = !isRegistering),
                child: Text(isRegistering
                    ? "Schon registriert?"
                    : "Noch kein Account?"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
