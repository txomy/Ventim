import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ventim_v1/features/auth/domain/usecases/login_usecase.dart';
import 'package:ventim_v1/features/auth/domain/usecases/logout_usecase.dart';
import 'package:ventim_v1/features/auth/domain/usecases/register_usecase.dart';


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
  }) async {
    _setLoading(true);
    try {
      final userCredential = await registerUseCase(email: email, password: password);
      _currentUser = userCredential.user;
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }
}
