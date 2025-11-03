import 'package:ventim_v1/features/events/domain/entities/event_entity.dart';
import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';

abstract class EventRepository {
  Future<void> createVentimEvent(VentimEventEntity event);
  Future<List<EventEntity>> getVisibleEventsForUser(String userId, List<String> friendIds);
}
