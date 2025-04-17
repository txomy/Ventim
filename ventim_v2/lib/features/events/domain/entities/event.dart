abstract class Event {
  final String id;
  final String name;
  final String location;
  final DateTime dateTime;
  final String description;
  final String organizer;
  final List<String> promoters;
  final String genre;
  final String topic;
  final List<String> guests;
  final double popularity;

  Event({
    required this.id,
    required this.name,
    required this.location,
    required this.dateTime,
    required this.description,
    required this.organizer,
    required this.promoters,
    required this.genre,
    required this.topic,
    required this.guests,
    required this.popularity,
  });
}