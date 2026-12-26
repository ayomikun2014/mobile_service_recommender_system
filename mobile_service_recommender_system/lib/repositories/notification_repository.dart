import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/notification_model.dart';
import '../services/supabase_service.dart';

class NotificationRepository {
  NotificationRepository({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  final List<NotificationModel> _demoNotifications = [];
  final Uuid _uuid = const Uuid();

  Future<NotificationModel> create(NotificationModel notification) async {
    final id = notification.id.isEmpty ? _uuid.v4() : notification.id;
    final model = NotificationModel(
      id: id,
      userId: notification.userId,
      title: notification.title,
      body: notification.body,
      type: notification.type,
      data: notification.data,
      isRead: notification.isRead,
      createdAt: notification.createdAt,
    );

    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoNotifications.add(model);
      return model;
    }

    // insert, not upsert: an upsert also has to satisfy the UPDATE policy
    // (auth.uid() = user_id), which fails for a notification addressed to the
    // other party — so none were ever written.
    await client.from('notifications').insert(model.toMap());
    return model;
  }

  Stream<List<NotificationModel>> watchForUser(String userId) {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return Stream.value(
        _demoNotifications.where((n) => n.userId == userId).toList(),
      );
    }

    return client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((list) {
          final items = list
              .map((d) => NotificationModel.fromMap(d, id: d['id']))
              .toList();
          items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return items;
        });
  }

  /// Clears the whole badge in one write, for the "Mark all read" action.
  Future<void> markAllRead(String userId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      for (var i = 0; i < _demoNotifications.length; i++) {
        final n = _demoNotifications[i];
        if (n.userId != userId || n.isRead) continue;
        _demoNotifications[i] = NotificationModel(
          id: n.id,
          userId: n.userId,
          title: n.title,
          body: n.body,
          type: n.type,
          data: n.data,
          isRead: true,
          createdAt: n.createdAt,
        );
      }
      return;
    }

    await client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }

  Future<void> markRead(String notificationId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoNotifications.indexWhere((n) => n.id == notificationId);
      if (idx >= 0) {
        final n = _demoNotifications[idx];
        _demoNotifications[idx] = NotificationModel(
          id: n.id,
          userId: n.userId,
          title: n.title,
          body: n.body,
          type: n.type,
          data: n.data,
          isRead: true,
          createdAt: n.createdAt,
        );
      }
      return;
    }

    await client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }
}
