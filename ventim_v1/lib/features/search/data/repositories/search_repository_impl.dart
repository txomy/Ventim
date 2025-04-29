import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/repositories/search_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchRepositoryImpl implements SearchRepository {
  final FirebaseFirestore firestore;

  SearchRepositoryImpl(this.firestore);

  @override
  Future<List<SearchResultEntity>> searchUsers(String query) async {
    final snapshot = await firestore
        .collection('users')
        .where('username', isGreaterThanOrEqualTo: query)
        .where('username', isLessThanOrEqualTo: '${query}z')
        .get();

    final q = query.toLowerCase();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return SearchResultEntity(
        id: doc.id,
        title: data['username'] ?? '',
        subtitle: '${data['firstName']} ${data['lastName']}'.trim(),
        type: SearchResultType.user,
      );
    }).where((result) {
      return result.title.toLowerCase().contains(q) ||
            result.subtitle.toLowerCase().contains(q);
    }).toList();
  }


  @override
  Future<List<SearchResultEntity>> searchVentims(String query) async {
    final snapshot = await firestore
        .collection('ventim_events')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: '${query}z')
        .get();

    final q = query.toLowerCase();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return SearchResultEntity(
        id: doc.id,
        title: data['name'] ?? '',
        subtitle: data['genre'] ?? '',
        type: SearchResultType.ventim,
      );
    }).where((result) {
      return result.title.toLowerCase().contains(q) ||
            result.subtitle.toLowerCase().contains(q);
    }).toList();
  }


  @override
  Future<List<SearchResultEntity>> searchOfficials(String query) async {
    final snapshot = await firestore
        .collection('official_events')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: '${query}z')
        .get();

    final q = query.toLowerCase();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return SearchResultEntity(
        id: doc.id,
        title: data['name'] ?? '',
        subtitle: data['genre'] ?? '',
        type: SearchResultType.official,
      );
    }).where((result) {
      return result.title.toLowerCase().contains(q) ||
            result.subtitle.toLowerCase().contains(q);
    }).toList();
  }
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepositoryImpl(FirebaseFirestore.instance);
});
