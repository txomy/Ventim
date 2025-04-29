import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:ventim_v1/features/events/presentation/widgets/ventim_type_selector.dart';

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
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                context.go('/login');
              }
            },
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => context.go('/search'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.search, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Suche nach Benutzern, Events...', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            Text(
              "Hallo, ${user?.email ?? 'Unbekannt'} 👋",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.event),
              label: const Text("Neues Ventim erstellen"),
              onPressed: () {
                showVentimTypeSelector(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
