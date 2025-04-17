class User {
  final String id;
  final String name;
  final int age;
  final String description;
  final bool verified;
  final String profileImage;
  final List<String> links;

  User({
    required this.id,
    required this.name,
    required this.age,
    required this.description,
    required this.verified,
    required this.profileImage,
    required this.links,
  });
}