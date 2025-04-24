import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/events/data/models/event_model.dart';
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
}
