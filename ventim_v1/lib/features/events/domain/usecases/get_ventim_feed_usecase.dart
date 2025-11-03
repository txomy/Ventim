import 'package:ventim_v1/features/events/domain/entities/event_entity.dart';
import 'package:ventim_v1/features/events/domain/repositories/event_repository.dart';
import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class GetVentimFeedUseCase {
  final EventRepository eventRepository;
  final FriendRepository friendRepository;

  GetVentimFeedUseCase({
    required this.eventRepository,
    required this.friendRepository,
  });

  Future<List<EventEntity>> execute(String userId) async {
    final friendIds = await friendRepository.getFriends(userId);
    return await eventRepository.getVisibleEventsForUser(userId, friendIds);
  }
}
