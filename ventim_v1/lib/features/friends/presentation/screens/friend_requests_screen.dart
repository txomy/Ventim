import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ventim_v1/features/friends/domain/usecases/get_incoming_friend_requests_usecase.dart';
import 'package:ventim_v1/features/friends/domain/usecases/accept_friend_request_usecase.dart';
import 'package:ventim_v1/features/friends/domain/usecases/reject_friend_request_usecase.dart';
import 'package:ventim_v1/features/friends/data/repositories/friend_repository_impl.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  List<String> incomingRequests = [];

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;
    final repo = FriendRepositoryImpl(firestore);
    final useCase = GetIncomingFriendRequestsUseCase(repo);

    final userId = auth.currentUser?.uid;
    if (userId == null) return;

    final requests = await useCase(userId);
    setState(() {
      incomingRequests = requests;
    });
  }

  Future<void> _accept(String requestId) async {
    final repo = FriendRepositoryImpl(FirebaseFirestore.instance);
    final acceptUseCase = AcceptFriendRequestUseCase(repo);

    await acceptUseCase(requestId);
    _loadRequests();
  }

  Future<void> _reject(String requestId) async {
    final repo = FriendRepositoryImpl(FirebaseFirestore.instance);
    final rejectUseCase = RejectFriendRequestUseCase(repo);

    await rejectUseCase(requestId);
    _loadRequests();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Freundschaftsanfragen")),
      body: ListView(
        children: incomingRequests.map((requestId) {
          return ListTile(
            title: Text("Anfrage: $requestId"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: () => _accept(requestId),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => _reject(requestId),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
