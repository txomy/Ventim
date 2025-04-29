import 'user_entity.dart';

class OfficialUserEntity extends UserEntity {
  final String organizationName;
  final String contactEmail;

  const OfficialUserEntity({
    required super.id,
    required super.userName,
    required super.description,
    required super.profileImage,
    required super.links,
    required this.organizationName,
    required this.contactEmail,
  });
}
