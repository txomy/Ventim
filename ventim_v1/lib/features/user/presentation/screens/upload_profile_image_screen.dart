import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:ventim_v1/features/user/domain/usecases/upload_profile_image_usecase.dart';
import 'package:ventim_v1/features/user/data/repositories/user_repository_impl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadProfileImageScreen extends StatefulWidget {
  const UploadProfileImageScreen({super.key});

  @override
  State<UploadProfileImageScreen> createState() => _UploadProfileImageScreenState();
}

class _UploadProfileImageScreenState extends State<UploadProfileImageScreen> {
  XFile? _selectedImage;
  bool _isUploading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);

    if (picked != null) {
      setState(() => _selectedImage = picked);
    }
  }

  Future<void> _uploadAndFinish(BuildContext context) async {
    if (_selectedImage == null) {
      if (context.mounted) context.go('/home');
      return;
    }

    setState(() => _isUploading = true);

    try {
      final bytes = await _selectedImage!.readAsBytes();

      final uploadUseCase = UploadProfileImageUseCase(
        UserRepositoryImpl(FirebaseFirestore.instance),
      );

      await uploadUseCase(bytes);

      if (context.mounted) context.go('/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fehler: $e')));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _selectedImage != null
        ? (kIsWeb
            ? Image.network(_selectedImage!.path, height: 120)
            : Image.file(File(_selectedImage!.path), height: 120))
        : const Icon(Icons.person, size: 120);

    return Scaffold(
      appBar: AppBar(title: const Text("Profilbild auswählen")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            preview,
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_library),
              label: const Text("Bild auswählen"),
            ),
            const Spacer(),
            if (_isUploading)
              const CircularProgressIndicator()
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      if (context.mounted) context.go('/home');
                    },
                    child: const Text("Überspringen"),
                  ),
                  ElevatedButton(
                    onPressed: () => _uploadAndFinish(context),
                    child: const Text("Bestätigen"),
                  ),
                ],
              )
          ],
        ),
      ),
    );
  }
}
