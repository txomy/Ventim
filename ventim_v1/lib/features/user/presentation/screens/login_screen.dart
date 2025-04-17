import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/user_firestore_service.dart'; // Pfad anpassen, falls du's woanders speicherst

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _age = TextEditingController();
  bool isRegistering = false;

  void _submit() async {
    try {
      if (isRegistering) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text.trim(),
        );

        // 🔥 Profil in Firestore speichern
        final userService = UserFirestoreService();
        await userService.createUserProfile(
          name: _name.text.trim(),
          age: int.tryParse(_age.text.trim()) ?? 0,
        );

      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text.trim(),
        );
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
                onPressed: () => setState(() => isRegistering = !isRegistering),
                child: Text(isRegistering ? "Schon registriert?" : "Noch kein Account?"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
