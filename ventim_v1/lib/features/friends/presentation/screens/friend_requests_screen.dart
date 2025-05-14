import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:ventim_v1/features/friends/data/repositories/friend_repository_impl.dart';
import 'package:ventim_v1/features/friends/data/services/friend_user_service.dart';

import 'package:ventim_v1/features/friends/domain/entities/friend_request_with_user_entity.dart';
import 'package:ventim_v1/features/friends/domain/usecases/get_incoming_friend_requests_usecase.dart';
import 'package:ventim_v1/features/friends/domain/usecases/accept_friend_request_usecase.dart';
import 'package:ventim_v1/features/friends/domain/usecases/reject_friend_request_usecase.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  List<FriendRequestWithUserEntity> requests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => isLoading = true);

    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;
    final userId = auth.currentUser?.uid;
    if (userId == null) return;

    final repo = FriendRepositoryImpl(firestore);
    final userService = FriendUserService(firestore);

    final useCase = GetIncomingFriendRequestsUseCase(
      repository: repo,
      userService: userService,
    );

    final result = await useCase(userId);
    setState(() {
      requests = result;
      isLoading = false;
    });
  }

  Future<void> _accept(String requestId) async {
    final useCase = AcceptFriendRequestUseCase(
      FriendRepositoryImpl(FirebaseFirestore.instance),
    );
    await useCase(requestId);
    _loadRequests();
  }

  Future<void> _reject(String requestId) async {
    final useCase = RejectFriendRequestUseCase(
      FriendRepositoryImpl(FirebaseFirestore.instance),
    );
    await useCase(requestId);
    _loadRequests();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Freundschaftsanfragen")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : requests.isEmpty
              ? const Center(child: Text("Keine offenen Anfragen"))
              : ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final item = requests[index];
                    final user = item.sender;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: user.profileImage.isNotEmpty
                            ? NetworkImage(user.profileImage)
                            : null,
                        child: user.profileImage.isEmpty
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      title: Text(user.userName),
                      subtitle: item.request.createdAt != null
                          ? Text('Angefragt am ${item.request.createdAt!.toLocal().toString().substring(0, 16)}')
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.check),
                            onPressed: () => _accept(item.requestId),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => _reject(item.requestId),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
