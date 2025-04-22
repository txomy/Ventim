import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EventFeedScreen extends StatelessWidget {
  const EventFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Event Feed')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('ventim_events') // 👈 deine Collection
            .orderBy('dateTime') // 👈 sortiert nach dem Event-Datum
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Noch keine Events.'));
          }

          final events = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final doc = events[index];
              final data = doc.data() as Map<String, dynamic>;

              final title = data['title'] ?? 'Kein Titel';
              final description = data['description'] ?? '';
              final location = data['location'] ?? '';
              final isPrivate = data['isPrivate'] ?? false;
              final dateTime = (data['dateTime'] as Timestamp).toDate();

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(description),
                      const SizedBox(height: 4),
                      Text('📍 Ort: $location'),
                      Text('🔒 ${isPrivate ? "Privat" : "Öffentlich"}'),
                    ],
                  ),
                  trailing: Text(
                    '${dateTime.day}.${dateTime.month}.${dateTime.year}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
