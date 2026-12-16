import '../entities/chat_message.dart';

/// Data boundary contract for real-time chat and system alerts.
abstract class ChatRepository {
  Future<List<ChatMessage>> getHistory(String tripId);
  Future<void> sendMessage(ChatMessage message);
  Stream<List<ChatMessage>> watchMessages(String tripId);
}
