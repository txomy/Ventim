import 'user_entity.dart';

class RegularUserEntity extends UserEntity {
  final int age;
  final bool verified;
  final List<String> friends;

  const RegularUserEntity({
    required super.id,
    required super.name,
    required super.description,
    required super.profileImage,
    required super.links,
    required this.age,
    required this.verified,
    required this.friends,
  });
}
