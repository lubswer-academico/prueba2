import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_theme.dart';
import '../../application/use_cases/get_chat_history_use_case.dart';
import '../../application/use_cases/send_chat_message_use_case.dart';
import '../../application/use_cases/watch_chat_messages_use_case.dart';
import '../../domain/entities/message_sender_role.dart';
import '../../domain/repositories/chat_repository.dart';
import '../bloc/chat_cubit.dart';
import '../widgets/chat_message_bubble.dart';

class ChatPage extends StatelessWidget {
  final String tripId;
  final MessageSenderRole currentRole;

  const ChatPage({
    super.key,
    required this.tripId,
    required this.currentRole,
  });

  @override
  Widget build(BuildContext context) {
    final chatRepo = context.read<ChatRepository>();

    return BlocProvider<ChatCubit>(
      create: (_) => ChatCubit(
        tripId: tripId,
        currentRole: currentRole,
        getChatHistoryUseCase: GetChatHistoryUseCase(chatRepo),
        sendChatMessageUseCase: SendChatMessageUseCase(chatRepo),
        watchChatMessagesUseCase: WatchChatMessagesUseCase(chatRepo),
      )..initialize(),
      child: _ChatView(currentRole: currentRole),
    );
  }
}

class _ChatView extends StatefulWidget {
  final MessageSenderRole currentRole;

  const _ChatView({required this.currentRole});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    context.read<ChatCubit>().sendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    final roleTitle = widget.currentRole == MessageSenderRole.driver
        ? 'Chat con Supervisor'
        : 'Chat con Conductor';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.forum_rounded, size: 20),
            const SizedBox(width: 10),
            Text(roleTitle),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocConsumer<ChatCubit, ChatState>(
              listenWhen: (prev, curr) =>
                  prev.messages.length != curr.messages.length,
              listener: (_, _) => _scrollToBottom(),
              builder: (context, state) {
                if (state.isLoading && state.messages.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: AppColors.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 36,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Aún no hay mensajes en este traslado.',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: state.messages.length,
                  itemBuilder: (context, index) {
                    return ChatMessageBubble(
                      message: state.messages[index],
                      currentUserRole: widget.currentRole,
                    );
                  },
                );
              },
            ),
          ),
          BlocBuilder<ChatCubit, ChatState>(
            buildWhen: (prev, curr) => prev.errorMessage != curr.errorMessage,
            builder: (context, state) {
              if (state.errorMessage == null) return const SizedBox.shrink();
              return Container(
                width: double.infinity,
                color: AppColors.dangerSoft,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(
                  state.errorMessage!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.danger,
                  ),
                ),
              );
            },
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _handleSend(),
                      decoration: const InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  BlocBuilder<ChatCubit, ChatState>(
                    buildWhen: (prev, curr) => prev.isSending != curr.isSending,
                    builder: (context, state) {
                      return FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onPressed: state.isSending ? null : _handleSend,
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Enviar'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
