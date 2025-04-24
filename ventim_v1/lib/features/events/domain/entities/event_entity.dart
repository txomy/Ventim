import 'genre.dart';

abstract class EventEntity {
  final String id;
  final String name;
  final String location;
  final DateTime dateTime;
  final String description;
  final Genre genre;
  final double popularity;

  final bool isPrivate;
  final bool request;
  final bool mutual;

  final List<String> organizerIds;
  final List<String> promoterIds;
  final List<String> guestIds;
  final List<String> whitelistIds;
  final List<String> requestlistIds;

  const EventEntity({
    required this.id,
    required this.name,
    required this.location,
    required this.dateTime,
    required this.description,
    required this.genre,
    required this.popularity,
    required this.isPrivate,
    required this.request,
    required this.mutual,
    required this.organizerIds,
    required this.promoterIds,
    required this.guestIds,
    required this.whitelistIds,
    required this.requestlistIds,
  });
}
