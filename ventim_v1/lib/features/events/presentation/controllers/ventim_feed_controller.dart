import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ventim_v1/features/events/domain/entities/event_entity.dart';
import 'package:ventim_v1/features/events/domain/repositories/event_repository.dart';
import 'package:ventim_v1/features/events/domain/usecases/get_ventim_feed_usecase.dart';
import 'package:ventim_v1/features/events/data/repositories/event_repository_impl.dart';

import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';
import 'package:ventim_v1/features/friends/data/repositories/friend_repository_impl.dart';

/// Provider für das EventRepository (ventim_events)
final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepositoryImpl(FirebaseFirestore.instance);
});

/// Provider für das FriendRepository
final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  return FriendRepositoryImpl(FirebaseFirestore.instance);
});

/// Provider für den UseCase, der den sichtbaren ventim-Feed lädt
final getVentimFeedUseCaseProvider = Provider<GetVentimFeedUseCase>((ref) {
  final eventRepo = ref.read(eventRepositoryProvider);
  final friendRepo = ref.read(friendRepositoryProvider);
  return GetVentimFeedUseCase(
    eventRepository: eventRepo,
    friendRepository: friendRepo,
  );
});

/// Provider für den sichtbaren Event-Feed (nur ventim_events)
final ventimFeedProvider = FutureProvider<List<EventEntity>>((ref) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return [];

  final useCase = ref.read(getVentimFeedUseCaseProvider);
  return await useCase.execute(user.uid);
});
