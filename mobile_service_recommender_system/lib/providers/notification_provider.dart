import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/notification_model.dart';
import 'auth_provider.dart';
import 'core_providers.dart';

final notificationsProvider =
    StreamProvider.family<List<NotificationModel>, String>((ref, userId) {
      return ref.watch(notificationRepositoryProvider).watchForUser(userId);
    });

final notificationServiceInitProvider = FutureProvider<void>((ref) async {
  await ref.watch(notificationServiceProvider).initialize();
});

/// Notifications for whoever is signed in, without each caller having to
/// thread the user id through.
final myNotificationsProvider = Provider<List<NotificationModel>>((ref) {
  final userId = ref.watch(authStateProvider).valueOrNull?.uid;
  if (userId == null || userId.isEmpty) return const [];
  return ref.watch(notificationsProvider(userId)).valueOrNull ?? const [];
});

/// Unread badge count for the signed-in user.
final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref.watch(myNotificationsProvider).where((n) => !n.isRead).length;
});

/// Ties this device's FCM token to whoever is signed in: registers on login,
/// releases on logout. Watched once from the app root — nothing else has to
/// remember to call it.
final pushRegistrationProvider = Provider<void>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  final service = ref.read(notificationServiceProvider);
  final users = ref.read(userRepositoryProvider);

  if (user == null) {
    unawaited(service.unregister(users.clearFcmToken));
  } else {
    unawaited(
      service.registerForUser(
        user.uid,
        (token) => users.updateFcmToken(user.uid, token),
      ),
    );
  }
});
