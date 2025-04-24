import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';

abstract class EventRepository {
  Future<void> createVentimEvent(VentimEventEntity event);
}
