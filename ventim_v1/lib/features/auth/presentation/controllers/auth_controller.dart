import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ventim_v1/features/auth/domain/usecases/login_usecase.dart';
import 'package:ventim_v1/features/auth/domain/usecases/logout_usecase.dart';
import 'package:ventim_v1/features/auth/domain/usecases/register_usecase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/user/domain/entities/official_user_entity.dart';
import 'package:ventim_v1/features/user/domain/entities/regular_user_entity.dart';
import 'package:ventim_v1/features/user/data/repositories/user_repository_impl.dart';
import 'package:ventim_v1/features/user/domain/usecases/create_user_usecase.dart';


class AuthController extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final RegisterUseCase registerUseCase;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  User? _currentUser;
  User? get currentUser => _currentUser;

  AuthController({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.registerUseCase
  });

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final userCredential = await loginUseCase(email: email, password: password);
      _currentUser = userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }


  Future<void> logout() async {
    _setLoading(true);
    try {
      await logoutUseCase();
      _currentUser = null;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> register({
    required String email,
    required String password,
    bool isOfficial = false, // 👈 NEU: Flag zur Typwahl
  }) async {
    _setLoading(true);
    try {
      final userCredential = await registerUseCase(email: email, password: password);
      final user = userCredential.user;
      if (user == null) throw Exception("Benutzer konnte nicht erstellt werden.");

      final createUserUseCase = CreateUserUseCase(UserRepositoryImpl(FirebaseFirestore.instance));

      if (isOfficial) {
        // 👤 OFFICIAL USER anlegen
        final newUser = OfficialUserEntity(
          id: user.uid,
          userName: '',            // Wird evtl. später per Screen ergänzt
          description: '',
          profileImage: '',
          links: [],
          organizationName: '',    // z. B. später aus Formular holen
          contactEmail: email,
        );
        print('O:User type is: ${newUser.runtimeType}');
        await createUserUseCase(newUser);
      } else {
        // 👤 REGULAR USER anlegen (Standard)
        final newUser = RegularUserEntity(
          id: user.uid,
          username: '',
          firstName: '',
          lastName: '',
          age: 0,
          verified: false,
          description: '',
          profileImage: '',
          links: [],
          friends: [],
        );
        print('R:User type is: ${newUser.runtimeType}');
        await createUserUseCase(newUser);
      }

      _currentUser = user;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }



  String _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Kein Nutzer mit dieser E-Mail gefunden.';
      case 'wrong-password':
        return 'Falsches Passwort.';
      case 'email-already-in-use':
        return 'Diese E-Mail wird bereits verwendet.';
      case 'invalid-email':
        return 'Ungültige E-Mail-Adresse.';
      case 'weak-password':
        return 'Passwort ist zu schwach.';
      default:
        return 'Ein unbekannter Fehler ist aufgetreten. (${e.code})';
    }
  }
}
