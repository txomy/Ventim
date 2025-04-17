import 'event.dart';

class Official extends Event {
  final String organizerName;

  Official({
    required super.id,
    required super.name,
    required super.location,
    required super.dateTime,
    required super.description,
    required super.organizer,
    required super.promoters,
    required super.genre,
    required super.topic,
    required super.guests,
    required super.popularity,
    required this.organizerName,
  });
}