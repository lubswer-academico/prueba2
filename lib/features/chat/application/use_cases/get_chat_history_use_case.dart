import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';

class GetChatHistoryUseCase {
  final ChatRepository _chatRepository;

  const GetChatHistoryUseCase(this._chatRepository);

  Future<List<ChatMessage>> execute(String tripId) {
    return _chatRepository.getHistory(tripId);
  }
}
