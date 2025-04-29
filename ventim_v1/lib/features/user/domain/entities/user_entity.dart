abstract class UserEntity {
  final String id;
  final String userName;
  final String description;
  final String profileImage;
  final List<String> links;

  const UserEntity({
    required this.id,
    required this.userName,
    required this.description,
    required this.profileImage,
    required this.links,
  });
}
