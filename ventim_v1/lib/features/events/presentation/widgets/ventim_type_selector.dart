import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // ⬅️ Wichtig für context.go
// import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';

Future<void> showVentimTypeSelector(BuildContext context) async {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Wähle einen Ventim-Typ", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.public),
              title: const Text('Open'),
              onTap: () {
                Navigator.pop(context); // Schließt das Modal
                context.go('/createVentimOpen'); // ✅ GoRouter Navigation
              },
            ),
            ListTile(
              leading: const Icon(Icons.group),
              title: const Text('Friends'),
              onTap: () {
                Navigator.pop(context);
                context.go('/createVentimFriends'); // ✅
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Private'),
              onTap: () {
                Navigator.pop(context);
                context.go('/createVentimPrivate'); // ✅
              },
            ),
          ],
        ),
      );
    },
  );
}
