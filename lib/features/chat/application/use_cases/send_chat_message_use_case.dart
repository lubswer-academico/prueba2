import '../../domain/entities/chat_message.dart';
import '../../domain/entities/message_sender_role.dart';
import '../../domain/repositories/chat_repository.dart';

class SendChatMessageUseCase {
  final ChatRepository _chatRepository;

  const SendChatMessageUseCase(this._chatRepository);

  Future<void> execute({
    required String tripId,
    required MessageSenderRole senderRole,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final message = ChatMessage(
      tripId: tripId,
      senderRole: senderRole,
      content: trimmed,
      createdAt: DateTime.now().toUtc(),
    );
    await _chatRepository.sendMessage(message);
  }
}
