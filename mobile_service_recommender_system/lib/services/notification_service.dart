import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mobile_service_recommender_system/routes/app_router.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';

import 'supabase_service.dart';

/// Background FCM handler. Must be top level and annotated, because Android
/// runs it in a separate isolate with no access to the app's state.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background FCM: ${message.messageId}');
}

class NotificationService {
  NotificationService({
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _local = localNotifications ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;

  /// Must match `default_notification_channel_id` in AndroidManifest.xml, or
  /// Android posts background notifications on an auto-created channel instead.
  static const String _androidChannelId = 'artisanlink_default';
  static const String _androidChannelName = 'ArtisanLink';
  static const String _androidChannelDescription =
      'Booking updates, messages and account alerts';

  String? _cachedToken;
  String? _currentUserId;
  bool _initialized = false;

  String? get cachedToken => _cachedToken;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // The channel has to exist before anything is posted to it on Android 8+.
    const channel = AndroidNotificationChannel(
      _androidChannelId,
      _androidChannelName,
      description: _androidChannelDescription,
      importance: Importance.high,
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    if (!SupabaseService.isDemoMode) {
      try {
        FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler,
        );

        await _messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
          await _local
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true);
        }

        _cachedToken = await _messaging.getToken();

        FirebaseMessaging.onMessage.listen(_showFromRemoteMessage);
        FirebaseMessaging.onMessageOpenedApp.listen(
          (m) => _routeFromData(m.data),
        );

        // Launched by tapping a notification while the app was closed — no
        // stream fires in that case.
        final initial = await _messaging.getInitialMessage();
        if (initial != null) _routeFromData(initial.data);
      } catch (e) {
        debugPrint('FCM init warning: $e');
      }
    }

    _initialized = true;
  }

  /// Points this device's token at [userId] and keeps it current when the OS
  /// rotates it. Without the refresh listener the stored token goes stale and
  /// pushes quietly stop arriving.
  Future<void> registerForUser(
    String userId,
    Future<void> Function(String token) persist,
  ) async {
    if (_currentUserId == userId && _cachedToken != null) return;
    _currentUserId = userId;

    if (SupabaseService.isDemoMode) return;

    try {
      _cachedToken ??= await _messaging.getToken();
      final token = _cachedToken;
      if (token != null && token.isNotEmpty) {
        await persist(token);
      }
      _messaging.onTokenRefresh.listen((refreshed) async {
        _cachedToken = refreshed;
        if (_currentUserId == userId) {
          await persist(refreshed);
        }
      });
    } catch (e) {
      debugPrint('Could not register for push: $e');
    }
  }

  /// Detaches this device from the account that just signed out, so it stops
  /// receiving that account's pushes.
  Future<void> unregister(Future<void> Function(String userId) clear) async {
    final userId = _currentUserId;
    _currentUserId = null;
    if (userId == null || SupabaseService.isDemoMode) return;
    try {
      await clear(userId);
    } catch (e) {
      debugPrint('Could not clear push token: $e');
    }
  }

  /// Kept for callers that pass their own persist function.
  Future<String?> saveToken(
    String userId,
    Future<void> Function(String token) persist,
  ) async {
    await registerForUser(userId, persist);
    return _cachedToken;
  }

  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    try {
      _routeFromData(jsonDecode(payload) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Could not read notification payload: $e');
    }
  }

  /// Sends the user to whatever the notification is about, falling back to the
  /// notifications list when the payload does not say.
  void _routeFromData(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString();
    final referenceId =
        (data['referenceId'] ?? data['reference_id'] ?? data['bookingId'])
            ?.toString();

    try {
      if (type.startsWith('booking') &&
          referenceId != null &&
          referenceId.isNotEmpty) {
        appRouter.push(AppRoutes.bookingDetailPath(referenceId));
        return;
      }

      if (type.contains('message') || type.contains('chat')) {
        final chatId = (data['chatId'] ?? data['conversationId'])?.toString();
        if (chatId != null && chatId.isNotEmpty) {
          appRouter.push(AppRoutes.chatThreadPath(chatId));
        } else {
          appRouter.push(AppRoutes.chat);
        }
        return;
      }

      appRouter.push(AppRoutes.notifications);
    } catch (e) {
      debugPrint('Could not route from notification: $e');
    }
  }

  Future<void> _showFromRemoteMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await showLocalNotification(
      title: notification.title ?? 'ArtisanLink',
      body: notification.body ?? '',
      // Encoded as JSON so the tap handler can read it back; `data.toString()`
      // produced a string nothing could parse.
      payload: jsonEncode(message.data),
    );
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannelId,
        _androidChannelName,
        channelDescription: _androidChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }
}
