import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/chat_message_model.dart';

class SupabaseChatRepository implements ChatRepository {
  static const String _table = 'chat_messages';

  final SupabaseClient _client;

  const SupabaseChatRepository(this._client);

  @override
  Future<List<ChatMessage>> getHistory(String tripId) async {
    try {
      final rows = await _client
          .from(_table)
          .select()
          .eq('trip_id', tripId)
          .order('created_at', ascending: true);

      return rows
          .map((row) => ChatMessageModel.fromJson(row).toEntity())
          .toList();
    } catch (e) {
      throw DataSourceFailure('Error al cargar historial de chat: $e');
    }
  }

  @override
  Future<void> sendMessage(ChatMessage message) async {
    try {
      final model = ChatMessageModel.fromEntity(message);
      await _client.from(_table).insert(model.toInsertJson());
    } catch (e) {
      throw DataSourceFailure('Error al enviar mensaje: $e');
    }
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String tripId) {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('trip_id', tripId)
        .order('created_at', ascending: true)
        .map(
          (rows) => rows
              .map((row) => ChatMessageModel.fromJson(row).toEntity())
              .toList(),
        );
  }
}
