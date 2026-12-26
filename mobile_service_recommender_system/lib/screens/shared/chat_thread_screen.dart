import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_recommender_system/models/message_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/chat_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';
import 'package:mobile_service_recommender_system/widgets/error_view.dart';

/// Live chat thread backed by the shared `messages` table, so conversations
/// are the same ones the companion ArtisanHub app sees.
class ChatThreadScreen extends ConsumerStatefulWidget {
  const ChatThreadScreen({super.key, this.threadId, this.chatId, this.title})
    : assert(threadId != null || chatId != null, 'Provide threadId or chatId');

  final String? threadId;
  final String? chatId;

  /// Name of the other participant, when the caller already knows it.
  final String? title;

  String get conversationId => threadId ?? chatId!;

  @override
  ConsumerState<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends ConsumerState<ChatThreadScreen> {
  final _input = TextEditingController();
  final _scrollController = ScrollController();
  bool _sending = false;
  bool _markedRead = false;

  @override
  void dispose() {
    _input.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Clears this thread's unread badge once, when it is first opened.
  ///
  /// Scheduled after the frame so the write never happens during build.
  void _markReadOnce(String userId) {
    if (_markedRead || userId.isEmpty) return;
    _markedRead = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await ref
            .read(chatRepositoryProvider)
            .markRead(chatId: widget.conversationId, userId: userId);
      } catch (_) {
        // Never block reading the thread on the badge update.
      }
    });
  }

  Future<void> _send(String senderId) async {
    // The send button and the keyboard's send action can both fire for one
    // gesture, so guard against posting the same text twice.
    if (_sending) return;

    final text = _input.text.trim();
    if (text.isEmpty) return;

    setState(() => _sending = true);
    _input.clear();

    try {
      await ref
          .read(chatRepositoryProvider)
          .sendText(
            chatId: widget.conversationId,
            senderId: senderId,
            text: text,
          );

      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      if (mounted) {
        // Give the text back rather than losing it.
        _input.text = text;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppError.message(e))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final me = ref.watch(authStateProvider).valueOrNull;
    final myId = me?.uid ?? '';
    final messagesAsync = ref.watch(
      chatMessagesProvider(widget.conversationId),
    );

    // Guarded so it only runs once per screen.
    _markReadOnce(myId);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? 'Chat')),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorView.from(
                e,
                onRetry: () =>
                    ref.invalidate(chatMessagesProvider(widget.conversationId)),
              ),
              data: (messages) {
                if (messages.isEmpty) {
                  return const Center(child: Text('Say hello 👋'));
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (_, i) {
                    final MessageModel m = messages[i];
                    final isMine = m.senderId == myId;
                    return Align(
                      alignment: isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: isMine
                              ? scheme.primary
                              : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          m.text,
                          style: AppTextStyles.bodyMedium(
                            color: isMine ? AppColors.white : null,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      enabled: myId.isNotEmpty,
                      decoration: const InputDecoration(
                        hintText: 'Type a message…',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(myId),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: myId.isEmpty ? null : () => _send(myId),
                    icon: const Icon(Icons.send),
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
