import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';
import 'package:ventim_v1/features/user/domain/entities/regular_user_entity.dart';
import 'package:ventim_v1/features/user/domain/entities/official_user_entity.dart';

class UserModel {
  static UserEntity fromMap(Map<String, dynamic> map, String id) {
    final type = map['type'] as String? ?? 'regular';

    if (type == 'official') {
      return OfficialUserEntity(
        id: id,
        name: map['name'],
        description: map['description'],
        profileImage: map['profileImage'],
        links: List<String>.from(map['links'] ?? []),
        organizationName: map['organizationName'],
        contactEmail: map['contactEmail'],
      );
    } else {
      return RegularUserEntity(
        id: id,
        name: map['name'],
        description: map['description'],
        profileImage: map['profileImage'],
        links: List<String>.from(map['links'] ?? []),
        age: map['age'],
        verified: map['verified'],
        friends: List<String>.from(map['friends'] ?? []),
      );
    }
  }

  static Map<String, dynamic> toMap(UserEntity user) {
    final base = {
      'id': user.id,
      'name': user.name,
      'description': user.description,
      'profileImage': user.profileImage,
      'links': user.links,
    };

    if (user is OfficialUserEntity) {
      return {
        ...base,
        'type': 'official',
        'organizationName': user.organizationName,
        'contactEmail': user.contactEmail,
      };
    } else if (user is RegularUserEntity) {
      return {
        ...base,
        'type': 'regular',
        'age': user.age,
        'verified': user.verified,
        'friends': user.friends,
      };
    }

    throw Exception('Unknown user type');
  }
}
