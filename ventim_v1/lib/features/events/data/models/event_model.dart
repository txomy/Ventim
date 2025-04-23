import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/events/domain/entities/event_entity.dart';
import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';
import 'package:ventim_v1/features/events/domain/entities/official_event_entity.dart';
import 'package:ventim_v1/features/user/data/models/user_model.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';
import 'package:ventim_v1/features/events/domain/entities/genre.dart';

class EventModel {
  static EventEntity fromMap(Map<String, dynamic> map, String id) {
    final type = map['type'] as String? ?? 'ventim';

    final genre = GenreExtension.fromString(map['genre']);

    List<UserEntity> parseUsers(dynamic list) {
      if (list == null) return [];
      return (list as List)
          .map((e) => UserModel.fromMap(e, e['id']))
          .toList();
    }

    if (type == 'official') {
      return OfficialEventEntity(
        id: id,
        name: map['name'],
        location: map['location'],
        dateTime: (map['dateTime'] as Timestamp).toDate(),
        description: map['description'],
        genre: genre,
        popularity: (map['popularity'] as num).toDouble(),
        request: map['request'],
        organizer: parseUsers(map['organizer']),
        promoters: parseUsers(map['promoters']),
        guests: parseUsers(map['guests']),
        requestlist: parseUsers(map['requestlist']),
      );
    } else {
      return VentimEventEntity(
        id: id,
        name: map['name'],
        location: map['location'],
        dateTime: (map['dateTime'] as Timestamp).toDate(),
        description: map['description'],
        genre: genre,
        popularity: (map['popularity'] as num).toDouble(),
        isPrivate: map['private'],
        request: map['request'],
        mutual: map['mutual'],
        organizer: parseUsers(map['organizer']),
        promoters: parseUsers(map['promoters']),
        guests: parseUsers(map['guests']),
        whitelist: parseUsers(map['whitelist']),
        requestlist: parseUsers(map['requestlist']),
        type: _stringToVentimType(map['ventimType']),
      );
    }
  }

  static Map<String, dynamic> toMap(EventEntity event) {
    List<Map<String, dynamic>> serializeUsers(List<UserEntity> users) =>
        users.map((u) => UserModel.toMap(u)).toList();

    final base = {
      'id': event.id,
      'name': event.name,
      'location': event.location,
      'dateTime': Timestamp.fromDate(event.dateTime),
      'description': event.description,
      'genre': event.genre.name,
      'popularity': event.popularity,
      'private': event.isPrivate,
      'request': event.request,
      'mutual': event.mutual,
      'organizer': serializeUsers(event.organizer),
      'promoters': serializeUsers(event.promoters),
      'guests': serializeUsers(event.guests),
      'whitelist': serializeUsers(event.whitelist),
      'requestlist': serializeUsers(event.requestlist),
    };

    if (event is VentimEventEntity) {
      return {
        ...base,
        'type': 'ventim',
        'ventimType': event.type.name,
      };
    } else if (event is OfficialEventEntity) {
      return {
        ...base,
        'type': 'official',
      };
    }

    throw Exception('Unknown event type');
  }

  static VentimType _stringToVentimType(String? str) {
    switch (str) {
      case 'friends':
        return VentimType.friends;
      case 'private':
        return VentimType.private;
      default:
        return VentimType.open;
    }
  }
}
