import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile_service_recommender_system/models/chat_thread.dart';
import 'package:mobile_service_recommender_system/models/user_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/chat_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';
import 'package:mobile_service_recommender_system/widgets/profile_avatar.dart';
import 'package:mobile_service_recommender_system/widgets/error_view.dart';

/// Names for the other side of each thread. The shared `conversations` table
/// stores participants as ids, so look the display names up once per user.
final _participantNameProvider =
    FutureProvider.family<UserModel?, String>((ref, userId) async {
  if (userId.isEmpty) return null;
  return ref.watch(userRepositoryProvider).getById(userId);
});

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myId = ref.watch(authStateProvider).valueOrNull?.uid ?? '';

    if (myId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Messages')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final threadsAsync = ref.watch(chatThreadsProvider(myId));

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: threadsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView.from(
          e,
          onRetry: () => ref.invalidate(chatThreadsProvider(myId)),
        ),
        data: (threads) {
          if (threads.isEmpty) {
            return const EmptyState(
              title: 'No conversations',
              message:
                  'Message an artisan from their profile to start chatting.',
              icon: Icons.chat_outlined,
            );
          }

          return ListView.separated(
            itemCount: threads.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) =>
                _ThreadTile(thread: threads[i], myId: myId),
          );
        },
      ),
    );
  }
}

class _ThreadTile extends ConsumerWidget {
  const _ThreadTile({required this.thread, required this.myId});

  final ChatThread thread;
  final String myId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otherId = thread.participantIds.firstWhere(
      (p) => p != myId,
      orElse: () => '',
    );
    final other = ref.watch(_participantNameProvider(otherId)).valueOrNull;
    final title = (other?.fullName.isNotEmpty ?? false)
        ? other!.fullName
        : 'Conversation';
    final unread = thread.unreadCounts[myId] ?? 0;

    return ListTile(
      leading: ProfileAvatar(
        name: title,
        imageUrl: other?.photoUrl,
        size: 48,
      ),
      title: Text(title, style: AppTextStyles.titleSmall()),
      subtitle: Text(
        thread.lastMessage ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (thread.lastMessageAt != null)
            Text(
              DateFormat.jm().format(thread.lastMessageAt!),
              style: AppTextStyles.caption(),
            ),
          if (unread > 0)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$unread',
                style: AppTextStyles.labelSmall(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
        ],
      ),
      onTap: () => context.push(
        AppRoutes.chatThreadPath(thread.id),
        extra: title,
      ),
    );
  }
}
