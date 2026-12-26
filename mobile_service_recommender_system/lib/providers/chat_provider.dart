import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_thread.dart';
import '../models/message_model.dart';
import 'auth_provider.dart';
import 'core_providers.dart';

final chatMessagesProvider = StreamProvider.family<List<MessageModel>, String>((
  ref,
  chatId,
) {
  return ref.watch(chatRepositoryProvider).streamMessages(chatId);
});

final chatThreadsProvider = StreamProvider.family<List<ChatThread>, String>((
  ref,
  userId,
) {
  return ref.watch(chatRepositoryProvider).streamThreadsForUser(userId);
});

/// Total unread messages across every thread for the signed-in user — drives
/// the Chat tab badge.
final unreadMessageCountProvider = Provider<int>((ref) {
  final userId = ref.watch(authStateProvider).valueOrNull?.uid;
  if (userId == null || userId.isEmpty) return 0;
  final threads =
      ref.watch(chatThreadsProvider(userId)).valueOrNull ?? const [];
  return threads.fold<int>(0, (sum, t) => sum + (t.unreadCounts[userId] ?? 0));
});
