import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';
import 'package:ventim_v1/features/user/data/models/user_model.dart';
import 'package:ventim_v1/features/user/domain/repositories/user_repository.dart';
import 'dart:typed_data';
import '../services/storage_service.dart';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:ventim_v1/features/user/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final FirebaseFirestore firestore;
  final StorageService storage;

  UserRepositoryImpl(this.firestore) : storage = StorageService();

  @override
  Future<void> createUser(UserEntity user) async {
    final doc = firestore.collection('users').doc(user.id);
    await doc.set(UserModel.toMap(user));
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    final result = await firestore
        .collection('users')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    return result.docs.isEmpty;
  }

  @override
  Future<void> updateUsername(String userId, String username) async {
    await firestore.collection('users').doc(userId).set(
      {'username': username},
      SetOptions(merge: true),
    );
  }

  @override
  Future<String> uploadProfileImage(String userId, Uint8List imageBytes) {
    return storage.uploadProfileImage(userId, imageBytes);
  }
}
