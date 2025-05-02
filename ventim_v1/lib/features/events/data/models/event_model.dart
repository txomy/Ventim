import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/events/domain/entities/event_entity.dart';
import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';
import 'package:ventim_v1/features/events/domain/entities/official_event_entity.dart';
import 'package:ventim_v1/features/events/domain/entities/genre.dart';

class EventModel {
  static EventEntity fromMap(Map<String, dynamic> map, String id) {
    final type = map['type'] as String? ?? 'ventim';

    final genre = GenreExtension.fromString(map['genre']);

    List<String> parseIds(dynamic list) {
      if (list == null) return [];
      return List<String>.from(list);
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
        organizerIds: parseIds(map['organizer']),
        promoterIds: parseIds(map['promoters']),
        guestIds: parseIds(map['guests']),
        requestlistIds: parseIds(map['requestlist']),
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
        isPrivate: map['isPrivate'] as bool? ?? false,
        request: map['request'] as bool? ?? false,
        mutual: map['mutual'] as bool? ?? false,
        organizerIds: parseIds(map['organizer']),
        promoterIds: parseIds(map['promoters']),
        guestIds: parseIds(map['guests']),
        whitelistIds: parseIds(map['whitelist']),
        requestlistIds: parseIds(map['requestlist']),
        type: _stringToVentimType(map['ventimType']),
      );
    }
  }

  /// Serialisiert ein EventEntity-Objekt zu einer Firestore-kompatiblen Map.
  /// 
  /// ⚠️ Hinweis:
  /// Das Feld `isPrivate` wird NICHT zur Bestimmung der Sichtbarkeit verwendet.
  /// Es ist ein abgeleitetes Feld basierend auf `ventimType`, 
  /// um Firestore-Filterungen zu ermöglichen.
  /// 
  /// Die Sichtbarkeitslogik erfolgt ausschließlich über:
  /// - `type`: 'ventim' oder 'official'
  /// - `ventimType`: 'open' | 'friends' | 'private'
  static Map<String, dynamic> toMap(EventEntity event) {
    Map<String, dynamic> base = {
      'id': event.id,
      'name': event.name,
      'location': event.location,
      'dateTime': Timestamp.fromDate(event.dateTime),
      'description': event.description,
      'genre': event.genre.name,
      'popularity': event.popularity,
      'isPrivate': event is VentimEventEntity &&
              (event.type == VentimType.friends || event.type == VentimType.private),
      'request': event.request,
      'mutual': event.mutual,
      'organizer': event.organizerIds,
      'promoters': event.promoterIds,
      'guests': event.guestIds,
      'whitelist': event.whitelistIds,
      'requestlist': event.requestlistIds,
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
