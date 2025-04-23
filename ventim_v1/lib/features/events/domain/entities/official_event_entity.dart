import 'event_entity.dart';

class OfficialEventEntity extends EventEntity {
  const OfficialEventEntity({
    required super.id,
    required super.name,
    required super.location,
    required super.dateTime,
    required super.description,
    required super.genre,
    required super.popularity,
    required super.request,
    required super.organizer,
    required super.promoters,
    required super.guests,
    required super.requestlist,
  }) : super(
          isPrivate: false,
          mutual: false,
          whitelist: const [],
        );
}
