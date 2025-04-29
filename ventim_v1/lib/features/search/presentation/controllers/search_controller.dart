import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/usecases/search_all_usecase.dart';

final searchControllerProvider =
    StateNotifierProvider<SearchController, List<SearchResultEntity>>(
  (ref) => SearchController(ref),
);

class SearchController extends StateNotifier<List<SearchResultEntity>> {
  final Ref ref;

  SearchController(this.ref) : super([]);

  Future<void> search(String query) async {
    if (query.isEmpty) {
      state = [];
      return;
    }

    final useCase = ref.read(searchUseCaseProvider);
    final results = await useCase(query);
    state = results;
  }
}
