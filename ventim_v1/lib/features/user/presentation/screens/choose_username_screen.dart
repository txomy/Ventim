import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ventim_v1/features/user/domain/usecases/check_username_available_usecase.dart';
import 'package:ventim_v1/features/user/data/repositories/user_repository_impl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:ventim_v1/features/user/domain/usecases/update_username_usecase.dart';

class ChooseUsernameScreen extends StatefulWidget {
  const ChooseUsernameScreen({super.key});

  @override
  State<ChooseUsernameScreen> createState() => _ChooseUsernameScreenState();
}

class _ChooseUsernameScreenState extends State<ChooseUsernameScreen> {
  final _controller = TextEditingController();
  bool? _isAvailable;
  Timer? _debounce;

  void _onChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 600), () async {
      final useCase = CheckUsernameAvailableUseCase(
        UserRepositoryImpl(FirebaseFirestore.instance),
      );
      final available = await useCase(value.trim());
      if (mounted) {
        setState(() => _isAvailable = available);
      }
    });
  }

  void _onNext() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final useCase = UpdateUsernameUseCase(
      UserRepositoryImpl(FirebaseFirestore.instance),
    );

    await useCase(uid, _controller.text.trim());

    if (mounted) context.go('/setupProfileImage');
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Benutzername wählen")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              onChanged: _onChanged,
              decoration: const InputDecoration(
                labelText: "Benutzername",
              ),
            ),
            const SizedBox(height: 12),
            if (_isAvailable == true)
              const Text("✅ Benutzername verfügbar", style: TextStyle(color: Colors.green))
            else if (_isAvailable == false)
              const Text("❌ Bereits vergeben", style: TextStyle(color: Colors.red)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isAvailable == true ? _onNext : null,
              child: const Text("Weiter"),
            ),
          ],
        ),
      ),
    );
  }
}
