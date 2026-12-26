import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/models/notification_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/providers/notification_provider.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';

/// The signed-in user's real notifications.
///
/// This screen used to render three hardcoded strings ("Kwame accepted your
/// pipe repair request"), and nothing on it was ever marked read — so the bell
/// badge only ever counted up. Opening an item now marks it read and takes the
/// user to whatever the notification is about, matching ArtisanHub.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  /// Marks the item read, then opens whatever it refers to.
  ///
  /// `watchForUser` is a realtime Supabase stream, so writing `is_read` flows
  /// straight back into [unreadNotificationCountProvider] and the badge drops
  /// on its own — nothing here has to touch the count.
  Future<void> _open(NotificationModel n) async {
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (!n.isRead) {
      try {
        await ref.read(notificationRepositoryProvider).markRead(n.id);
      } catch (e) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text(AppError.message(e))));
        }
      }
    }

    if (!mounted) return;
    final destination = _destinationFor(n);
    if (destination == null) return;
    router.push(destination, extra: _titleFor(n));
  }

  Future<void> _markAllRead() async {
    final userId = ref.read(authStateProvider).valueOrNull?.uid;
    if (userId == null || userId.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(notificationRepositoryProvider).markAllRead(userId);
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(AppError.message(e))));
      }
    }
  }

  /// Where the event actually happened, or null when there is nowhere to go.
  ///
  /// Booking notices are raised by this app; message notices are written by
  /// ArtisanHub into the shared table, which is why both key shapes are read
  /// here rather than assuming one.
  static String? _destinationFor(NotificationModel n) {
    final data = n.data;
    final reference =
        (data['referenceId'] ?? data['bookingId'] ?? data['chatId']) as String?;
    if (reference == null || reference.isEmpty) return null;

    if (n.type.startsWith('booking')) {
      return AppRoutes.bookingDetailPath(reference);
    }
    if (n.type == 'new_message' || n.type == 'message') {
      final chatId = (data['chatId'] as String?) ?? reference;
      return AppRoutes.chatThreadPath(chatId);
    }
    return null;
  }

  /// Chat threads take their app-bar title as a route extra.
  static String? _titleFor(NotificationModel n) {
    if (n.type != 'new_message' && n.type != 'message') return null;
    final name = n.data['otherUserName'] as String?;
    return (name != null && name.isNotEmpty) ? name : n.title;
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(myNotificationsProvider);
    final unread = ref.watch(unreadNotificationCountProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              title: 'All caught up',
              message: 'You have no new notifications.',
              icon: Icons.notifications_none,
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final item = items[i];
                final canOpen = _destinationFor(item) != null;
                return ListTile(
                  onTap: () => _open(item),
                  leading: CircleAvatar(
                    backgroundColor: item.isRead
                        ? scheme.surfaceContainerHighest
                        : scheme.primaryContainer,
                    child: Icon(
                      _iconFor(item.type),
                      color: item.isRead ? scheme.outline : scheme.primary,
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: AppTextStyles.titleSmall().copyWith(
                      fontWeight: item.isRead
                          ? FontWeight.w500
                          : FontWeight.w700,
                    ),
                  ),
                  subtitle: item.body.isEmpty ? null : Text(item.body),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _ago(item.createdAt),
                        style: AppTextStyles.caption(),
                      ),
                      if (canOpen)
                        Icon(Icons.chevron_right, color: scheme.outline),
                    ],
                  ),
                );
              },
            ),
    );
  }

  static IconData _iconFor(String type) {
    if (type == 'new_message' || type == 'message') {
      return Icons.chat_bubble_outline;
    }
    if (type.contains('payment')) return Icons.payments_outlined;
    if (type.contains('price')) return Icons.sell_outlined;
    if (type.startsWith('booking')) return Icons.event_available_outlined;
    if (type.contains('review')) return Icons.star_outline;
    return Icons.notifications_active_outlined;
  }

  /// Short relative time, matching the "2h ago" shape the mock used.
  static String _ago(DateTime when) {
    final diff = DateTime.now().difference(when);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }
}
