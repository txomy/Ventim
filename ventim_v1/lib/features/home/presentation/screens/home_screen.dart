import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../events/presentation/screens/create_event_screen.dart'; 

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ventim Home"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Abmelden",
            onPressed: () => FirebaseAuth.instance.signOut(),
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Hallo, ${user?.email ?? 'Unbekannt'} 👋",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.event),
              label: const Text("Neues Event erstellen"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateEventScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
