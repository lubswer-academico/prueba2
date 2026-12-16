import '../../domain/entities/chat_message.dart';
import '../../domain/entities/message_sender_role.dart';

class ChatMessageModel {
  final String? id;
  final String tripId;
  final String senderRole;
  final String content;
  final DateTime createdAt;

  const ChatMessageModel({
    this.id,
    required this.tripId,
    required this.senderRole,
    required this.content,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String?,
      tripId: json['trip_id'] as String,
      senderRole: json['sender_role'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
    );
  }

  factory ChatMessageModel.fromEntity(ChatMessage entity) {
    return ChatMessageModel(
      id: entity.id,
      tripId: entity.tripId,
      senderRole: _roleToString(entity.senderRole),
      content: entity.content,
      createdAt: entity.createdAt.toUtc(),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'trip_id': tripId,
      'sender_role': senderRole,
      'content': content,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  ChatMessage toEntity() {
    return ChatMessage(
      id: id,
      tripId: tripId,
      senderRole: _stringToRole(senderRole),
      content: content,
      createdAt: createdAt,
    );
  }

  static String _roleToString(MessageSenderRole role) {
    switch (role) {
      case MessageSenderRole.driver:
        return 'driver';
      case MessageSenderRole.supervisor:
        return 'supervisor';
      case MessageSenderRole.system:
        return 'system';
    }
  }

  static MessageSenderRole _stringToRole(String value) {
    switch (value) {
      case 'driver':
        return MessageSenderRole.driver;
      case 'supervisor':
        return MessageSenderRole.supervisor;
      case 'system':
      default:
        return MessageSenderRole.system;
    }
  }
}
