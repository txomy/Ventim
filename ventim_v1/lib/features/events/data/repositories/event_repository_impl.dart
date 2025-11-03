import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/events/data/models/event_model.dart';
import 'package:ventim_v1/features/events/domain/entities/event_entity.dart';
import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';
import 'package:ventim_v1/features/events/domain/repositories/event_repository.dart';

class EventRepositoryImpl implements EventRepository {
  final FirebaseFirestore firestore;

  EventRepositoryImpl(this.firestore);

  @override
  Future<void> createVentimEvent(VentimEventEntity event) async {
    final doc = firestore.collection('ventim_events').doc(event.id);
    await doc.set(EventModel.toMap(event));
  }

  @override
  Future<List<EventEntity>> getVisibleEventsForUser(String userId, List<String> friendIds) async {
    final snapshot = await firestore.collection('ventim_events').get();

    return snapshot.docs
        .map((doc) => EventModel.fromMap(doc.data(), doc.id))
        .where((event) {
          if (event is! VentimEventEntity) return false;

          switch (event.type) {
            case VentimType.open:
              return true;
            case VentimType.friends:
              return event.organizerIds.any(friendIds.contains);
            case VentimType.private:
              return event.whitelistIds.contains(userId);
          }
        })
        .toList();
  }
}
