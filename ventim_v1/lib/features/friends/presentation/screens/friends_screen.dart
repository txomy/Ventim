import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ventim_v1/features/friends/domain/usecases/get_friends_usecase.dart';
import 'package:ventim_v1/features/friends/data/repositories/friend_repository_impl.dart';
import 'package:ventim_v1/features/friends/data/services/friend_user_service.dart';
import 'package:ventim_v1/features/user/domain/entities/user_entity.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  List<UserEntity> friends = [];

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;
    final repo = FriendRepositoryImpl(firestore);
    final useCase = GetFriendsUseCase(repo);

    final userId = auth.currentUser?.uid;
    if (userId == null) return;

    final friendIds = await useCase(userId);

    final friendUserService = FriendUserService(firestore);
    final friendUsers = await friendUserService.getUsersByIds(friendIds);

    setState(() {
      friends = friendUsers;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Deine Freunde")),
      body: ListView(
        children: [
          ListTile(
            title: const Text("Freundschaftsanfragen"),
            leading: const Icon(Icons.group_add),
            onTap: () => context.push('/friendRequests'),
          ),
          const Divider(),
          ...friends.map((user) => ListTile(
                leading: CircleAvatar(
                  backgroundImage: user.profileImage.isNotEmpty
                      ? NetworkImage(user.profileImage)
                      : null,
                  child: user.profileImage.isEmpty
                      ? const Icon(Icons.person)
                      : null,
                ),
                title: Text(user.userName),
                subtitle: Text(user.id),
              )),
        ],
      ),
    );
  }
}
