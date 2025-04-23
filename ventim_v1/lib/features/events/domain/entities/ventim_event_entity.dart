import 'event_entity.dart';

enum VentimType {
  open,
  friends,
  private,
}

class VentimEventEntity extends EventEntity {
  final VentimType type;

  const VentimEventEntity({
    required super.id,
    required super.name,
    required super.location,
    required super.dateTime,
    required super.description,
    required super.genre,
    required super.popularity,
    required super.isPrivate,
    required super.request,
    required super.mutual,
    required super.organizer,
    required super.promoters,
    required super.guests,
    required super.whitelist,
    required super.requestlist,
    required this.type,
  });
}
