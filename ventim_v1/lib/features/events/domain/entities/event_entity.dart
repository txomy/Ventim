import 'genre.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';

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

  final List<UserEntity> organizer;
  final List<UserEntity> promoters;
  final List<UserEntity> guests;
  final List<UserEntity> whitelist;
  final List<UserEntity> requestlist;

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
    required this.organizer,
    required this.promoters,
    required this.guests,
    required this.whitelist,
    required this.requestlist,
  });
}
