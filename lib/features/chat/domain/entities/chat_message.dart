import 'package:equatable/equatable.dart';

import 'message_sender_role.dart';

class ChatMessage extends Equatable {
  final String? id;
  final String tripId;
  final MessageSenderRole senderRole;
  final String content;
  final DateTime createdAt;

  const ChatMessage({
    this.id,
    required this.tripId,
    required this.senderRole,
    required this.content,
    required this.createdAt,
  });

  bool get isSystem => senderRole == MessageSenderRole.system;

  @override
  List<Object?> get props => [id, tripId, senderRole, content, createdAt];
}
