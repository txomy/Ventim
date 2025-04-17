import 'event.dart';

class Ventim extends Event {
  final String visibility;
  final List<String> invitedUsers;
  final List<String> whitelist;

  Ventim({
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
    required this.visibility,
    required this.invitedUsers,
    required this.whitelist,
  });
}