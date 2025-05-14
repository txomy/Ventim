import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ventim_v1/features/friends/domain/usecases/send_friend_request_usecase.dart';
import 'package:ventim_v1/features/friends/data/repositories/friend_repository_impl.dart';
import 'package:ventim_v1/features/user/data/models/user_model.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  const UserProfileScreen({required this.userId, super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  UserEntity? user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final firestore = FirebaseFirestore.instance;
    final doc = await firestore.collection('regular_user').doc(widget.userId).get();
    if (doc.exists) {
      setState(() {
        user = UserModel.fromMap(doc.data()!, doc.id);
      });
    }
  }

  Future<void> _sendRequest() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final useCase = SendFriendRequestUseCase(FriendRepositoryImpl(FirebaseFirestore.instance));
    try {
      await useCase(currentUser.uid, widget.userId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Anfrage gesendet!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: Text(user!.userName)),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: user!.profileImage.isNotEmpty
                ? NetworkImage(user!.profileImage)
                : null,
            child: user!.profileImage.isEmpty ? const Icon(Icons.person, size: 50) : null,
          ),
          const SizedBox(height: 16),
          Text(user!.userName, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _sendRequest,
            child: const Text('+ Adden'),
          ),
        ],
      ),
    );
  }
}
