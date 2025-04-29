import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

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

  @override
  Future<void> updateProfileImageUrl(String userId, String imageUrl) async {
    await firestore.collection('users').doc(userId).update({
      'profileImage': imageUrl,
    });
  }
}
