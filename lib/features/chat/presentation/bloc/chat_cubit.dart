import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/use_cases/get_chat_history_use_case.dart';
import '../../application/use_cases/send_chat_message_use_case.dart';
import '../../application/use_cases/watch_chat_messages_use_case.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/message_sender_role.dart';

class ChatState extends Equatable {
  final List<ChatMessage> messages;
  final bool isLoading;
  final bool isSending;
  final String? errorMessage;

  const ChatState({
    this.messages = const [],
    this.isLoading = true,
    this.isSending = false,
    this.errorMessage,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    bool? isSending,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [messages, isLoading, isSending, errorMessage];
}

class ChatCubit extends Cubit<ChatState> {
  final String _tripId;
  final MessageSenderRole _currentRole;
  final GetChatHistoryUseCase _getChatHistoryUseCase;
  final SendChatMessageUseCase _sendChatMessageUseCase;
  final WatchChatMessagesUseCase _watchChatMessagesUseCase;

  StreamSubscription<List<ChatMessage>>? _subscription;

  ChatCubit({
    required this._tripId,
    required this._currentRole,
    required this._getChatHistoryUseCase,
    required this._sendChatMessageUseCase,
    required this._watchChatMessagesUseCase,
  }) : super(const ChatState());

  Future<void> initialize() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final history = await _getChatHistoryUseCase.execute(_tripId);
      if (!isClosed) {
        emit(state.copyWith(messages: history, isLoading: false));
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'No se pudo cargar el historial de chat.',
          ),
        );
      }
    }

    _subscription?.cancel();
    _subscription = _watchChatMessagesUseCase.execute(_tripId).listen(
      (messages) {
        if (!isClosed) {
          emit(
            state.copyWith(
              messages: messages,
              isLoading: false,
              clearError: true,
            ),
          );
        }
      },
      onError: (_) {
        if (!isClosed) {
          emit(
            state.copyWith(
              isLoading: false,
              errorMessage: 'Conexión de chat inestable.',
            ),
          );
        }
      },
    );
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    emit(state.copyWith(isSending: true, clearError: true));
    try {
      await _sendChatMessageUseCase.execute(
        tripId: _tripId,
        senderRole: _currentRole,
        content: trimmed,
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(errorMessage: 'No se pudo enviar el mensaje.'),
        );
      }
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isSending: false));
      }
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
