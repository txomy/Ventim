import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/search_repository.dart';
import '../entities/search_result_entity.dart';
import 'package:ventim_v1/features/search/data/repositories/search_repository_impl.dart';

final searchUseCaseProvider = Provider<SearchAllUseCase>((ref) {
  final repo = ref.read(searchRepositoryProvider);
  return SearchAllUseCase(repo);
});

class SearchAllUseCase {
  final SearchRepository repository;

  SearchAllUseCase(this.repository);

  Future<List<SearchResultEntity>> call(String query) async {
    final userResults = await repository.searchUsers(query);
    final ventimResults = await repository.searchVentims(query);
    final officialResults = await repository.searchOfficials(query);

    return [...userResults, ...ventimResults, ...officialResults];
  }
}
