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
    required super.organizerIds,
    required super.promoterIds,
    required super.guestIds,
    required super.requestlistIds,
  }) : super(
          isPrivate: false,
          mutual: false,
          whitelistIds: const [],
        );
}
