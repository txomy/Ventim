import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';
import 'package:ventim_v1/features/user/domain/entities/regular_user_entity.dart';
import 'package:ventim_v1/features/user/domain/entities/official_user_entity.dart';

class UserModel {
  static UserEntity fromMap(Map<String, dynamic> map, String id) {
    final type = map['type'] as String? ?? 'regular';

    if (type == 'official') {
      return OfficialUserEntity(
        id: id,
        userName: map['username'] ?? '',
        description: map['description'] ?? '',
        profileImage: map['profileImage'] ?? '',
        links: List<String>.from(map['links'] ?? []),
        organizationName: map['organizationName'] ?? '',
        contactEmail: map['contactEmail'] ?? '',
      );
    } else {
      return RegularUserEntity(
        id: id,
        username: map['username'] ?? '',
        firstName: map['firstName'] ?? '',
        lastName: map['lastName'] ?? '',
        age: map['age'] ?? 0,
        verified: map['verified'] ?? false,
        friends: List<String>.from(map['friends'] ?? []),
        description: map['description'] ?? '',
        profileImage: map['profileImage'] ?? '',
        links: List<String>.from(map['links'] ?? []),
      );
    }
  }

  static Map<String, dynamic> toMap(UserEntity user) {
    final base = {
      'id': user.id,
      'username': user.userName,
      'description': user.description,
      'profileImage': user.profileImage,
      'links': user.links,
    };

    if (user is OfficialUserEntity) {
      print('Saving OfficialUserEntity to Firestore: ${user.userName}');
      return {
        ...base,
        'type': 'official',
        'organizationName': user.organizationName,
        'contactEmail': user.contactEmail,
      };
    } else if (user is RegularUserEntity) {
      print('Saving RegularUserEntity to Firestore: ${user.username}');
      return {
        ...base,
        'type': 'regular',
        'firstName': user.firstName,
        'lastName': user.lastName,
        'age': user.age,
        'verified': user.verified,
        'friends': user.friends,
      };
    }

    throw Exception('Unknown user type');
  }
}
