import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventFeedScreen extends StatelessWidget {
  const EventFeedScreen({super.key});

  Future<List<Map<String, dynamic>>> fetchRecommendedEvents() async {
    final firestore = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final regDoc = await firestore.collection('regular_user').doc(user.uid).get();
    final userDoc = regDoc.exists
        ? regDoc
        : await firestore.collection('official_user').doc(user.uid).get();

    final userData = userDoc.data() ?? {};
    final userCity = userData['city'] ?? '';
    final interests = List<String>.from(userData['interests'] ?? []);
    final friends = List<String>.from(userData['friendIds'] ?? []);

    final query = await firestore.collection('ventim_events').get();

    final scoredEvents = query.docs.map((doc) {
      final data = doc.data();
      double score = 0;

      // Scoring basierend auf Interessen, Stadt, Freunde etc.
      if (data['location'] == userCity) score += 2;
      if ((data['tags'] ?? []).any((tag) => interests.contains(tag))) score += 3;
      if (friends.contains(data['organizerId'])) score += 5;
      if ((data['attendees'] ?? []).length > 20) score += 1;
      if (data['type'] == 'official') score += 1;

      return {...data, 'score': score};
    }).toList();

    scoredEvents.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));
    return scoredEvents;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Empfohlene Events')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchRecommendedEvents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final events = snapshot.data!;
          if (events.isEmpty) return const Center(child: Text('Keine passenden Events gefunden.'));

          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final dateTime = (event['dateTime'] as Timestamp?)?.toDate();
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(event['title'] ?? 'Kein Titel'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event['description'] ?? ''),
                      Text('📍 ${event['location'] ?? 'Unbekannt'}'),
                      Text('🔒 ${_visibilityLabel(event)}'),
                      Text('Score: ${event['score']?.toStringAsFixed(1)}'),
                    ],
                  ),
                  trailing: Text(
                    dateTime != null
                        ? '${dateTime.day}.${dateTime.month}.${dateTime.year}'
                        : '',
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

String _visibilityLabel(Map<String, dynamic> event) {
  if (event['type'] == 'official') return 'Veranstalter';
  switch (event['ventimType']) {
    case 'private':
      return 'Nur eingeladen';
    case 'friends':
      return 'Nur Freunde';
    default:
      return 'Öffentlich';
  }
}
