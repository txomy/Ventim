import '../entities/search_result_entity.dart';

abstract class SearchRepository {
  Future<List<SearchResultEntity>> searchUsers(String query);
  Future<List<SearchResultEntity>> searchVentims(String query);
  Future<List<SearchResultEntity>> searchOfficials(String query);
}
