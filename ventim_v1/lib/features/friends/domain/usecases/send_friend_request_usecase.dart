import 'package:ventim_v1/features/friends/domain/repositories/friend_repository.dart';

class SendFriendRequestUseCase {
  final FriendRepository repository;

  SendFriendRequestUseCase(this.repository);

  Future<void> call(String senderId, String receiverId) {
    return repository.sendFriendRequest(senderId, receiverId);
  }
}
