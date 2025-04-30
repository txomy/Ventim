import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/entities/official_user_entity.dart';
import '../../domain/entities/regular_user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class UserRepositoryImpl implements UserRepository {
  final FirebaseFirestore firestore;
  final StorageService storage;

  UserRepositoryImpl(this.firestore) : storage = StorageService();

  CollectionReference<Map<String, dynamic>> _getCollectionForUser(UserEntity user) {
    if (user is RegularUserEntity) {
      return firestore.collection('regular_user');
    } else if (user is OfficialUserEntity) {
      return firestore.collection('official_user');
    } else {
      throw Exception('Unsupported user type');
    }
  }

  Future<CollectionReference<Map<String, dynamic>>> _getCollectionForUserById(String userId) async {
    final regDoc = await firestore.collection('regular_user').doc(userId).get();
    if (regDoc.exists) return firestore.collection('regular_user');

    final offDoc = await firestore.collection('official_user').doc(userId).get();
    if (offDoc.exists) return firestore.collection('official_user');

    throw Exception('User not found in any user collection.');
  }

  @override
  Future<void> createUser(UserEntity user) async {
    final collection = _getCollectionForUser(user);
    print('Saving user to: ${collection.path}');
    await collection.doc(user.id).set(UserModel.toMap(user));
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    final regSnap = await firestore
        .collection('regular_user')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    if (regSnap.docs.isNotEmpty) return false;

    final offSnap = await firestore
        .collection('official_user')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    return offSnap.docs.isEmpty;
  }

  @override
  Future<void> updateUsername(String userId, String username) async {
    final collection = await _getCollectionForUserById(userId);
    await collection.doc(userId).set(
      {'username': username},
      SetOptions(merge: true),
    );
  }

  @override
  Future<String> uploadProfileImage(String userId, Uint8List imageBytes) {
    return storage.uploadProfileImage(userId, imageBytes);
  }

  @override
  Future<void> updateProfileImageUrl(String userId, String imageUrl) async {
    final collection = await _getCollectionForUserById(userId);
    await collection.doc(userId).update({
      'profileImage': imageUrl,
    });
  }
}
