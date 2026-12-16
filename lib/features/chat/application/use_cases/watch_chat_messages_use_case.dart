import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';

class WatchChatMessagesUseCase {
  final ChatRepository _chatRepository;

  const WatchChatMessagesUseCase(this._chatRepository);

  Stream<List<ChatMessage>> execute(String tripId) {
    return _chatRepository.watchMessages(tripId);
  }
}
