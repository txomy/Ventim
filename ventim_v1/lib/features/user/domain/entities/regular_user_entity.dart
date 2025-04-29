import 'user_entity.dart';

class RegularUserEntity extends UserEntity {
  final String username;
  final String firstName;
  final String lastName;
  final int age;
  final bool verified;
  final List<String> friends;

  const RegularUserEntity({
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.verified,
    required this.friends,
    required super.id,
    required super.description,
    required super.profileImage,
    required super.links,
  }) : super(userName: username);
}
