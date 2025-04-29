enum SearchResultType { user, ventim, official }

class SearchResultEntity {
  final String id;
  final String title;
  final String subtitle;
  final SearchResultType type;

  SearchResultEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
  });
}
