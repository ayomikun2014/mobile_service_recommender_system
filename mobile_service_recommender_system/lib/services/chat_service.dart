import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/chat_thread.dart';
import '../models/message_model.dart';
import 'supabase_service.dart';
import 'package:flutter/foundation.dart';

class ChatService {
  ChatService({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  final Uuid _uuid = const Uuid();

  final Map<String, List<MessageModel>> _demoMessages = {};
  final Map<String, ChatThread> _demoThreads = {};
  final Map<String, StreamController<List<MessageModel>>> _demoStreams = {};

  Future<ChatThread> getOrCreateChat({
    required String userIdA,
    required String userIdB,
  }) async {
    final participants = [userIdA, userIdB]..sort();
    final chatId = participants.join('_');

    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return _demoThreads.putIfAbsent(
        chatId,
        () => ChatThread(
          id: chatId,
          participantIds: participants,
          lastMessageAt: DateTime.now(),
        ),
      );
    }

    final res = await client
        .from('conversations')
        .select()
        .eq('id', chatId)
        .maybeSingle();
    if (res != null) {
      return ChatThread.fromMap(res, id: res['id']);
    }

    final thread = ChatThread(
      id: chatId,
      participantIds: participants,
      lastMessageAt: DateTime.now(),
    );

    await client.from('conversations').upsert(thread.toMap());
    return thread;
  }

  /// The shared `messages` table requires a recipient. Thread ids are the two
  /// participant ids sorted and joined with `_`, so the recipient is simply
  /// the half that isn't the sender.
  String _recipientFrom(String chatId, String senderId) {
    final parts = chatId.split('_');
    return parts.firstWhere((p) => p != senderId, orElse: () => '');
  }

  /// Which unread column on `conversations` belongs to [userId].
  ///
  /// The shared table names its two sides `client`/`artisan`, and both apps
  /// assign the sorted-first participant id to `client_id`, so the position of
  /// the id inside the thread id decides the column — not the user's role.
  String? _unreadColumnFor(String chatId, String userId) {
    final parts = chatId.split('_');
    if (parts.length < 2) return null;
    if (parts[0] == userId) return 'unread_count_client';
    if (parts[1] == userId) return 'unread_count_artisan';
    return null;
  }

  /// Reads the recipient's current unread tally so it can be bumped by one.
  Future<int> _currentUnread(
    SupabaseClient client,
    String chatId,
    String column,
  ) async {
    try {
      final row = await client
          .from('conversations')
          .select(column)
          .eq('id', chatId)
          .maybeSingle();
      return ((row?[column] as num?) ?? 0).toInt();
    } catch (_) {
      return 0;
    }
  }

  Future<MessageModel> sendText({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    final message = MessageModel(
      id: _uuid.v4(),
      chatId: chatId,
      senderId: senderId,
      text: text,
      type: 'text',
      createdAt: DateTime.now(),
    );

    await _persistMessage(chatId, message, preview: text);
    return message;
  }

  Future<MessageModel> sendImage({
    required String chatId,
    required String senderId,
    required String imageUrl,
  }) async {
    final message = MessageModel(
      id: _uuid.v4(),
      chatId: chatId,
      senderId: senderId,
      imageUrl: imageUrl,
      type: 'image',
      createdAt: DateTime.now(),
    );

    await _persistMessage(chatId, message, preview: '📷 Image');
    return message;
  }

  Future<void> _persistMessage(
    String chatId,
    MessageModel message, {
    required String preview,
  }) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoMessages.putIfAbsent(chatId, () => []).add(message);
      final thread = _demoThreads[chatId];
      if (thread != null) {
        _demoThreads[chatId] = ChatThread(
          id: thread.id,
          participantIds: thread.participantIds,
          lastMessage: preview,
          lastMessageAt: message.createdAt,
          unreadCounts: thread.unreadCounts,
        );
      }
      _demoStreams[chatId]?.add(List.from(_demoMessages[chatId] ?? []));
      return;
    }

    final recipientId = _recipientFrom(chatId, message.senderId);
    await client
        .from('messages')
        .insert(
          message.toMap(recipientId: recipientId.isEmpty ? null : recipientId),
        );

    // Bump the recipient's unread tally so their badge lights up — the
    // companion app does the same, and both read the same columns.
    final unreadColumn = _unreadColumnFor(chatId, recipientId);
    final unread = unreadColumn == null
        ? 0
        : await _currentUnread(client, chatId, unreadColumn) + 1;

    await client
        .from('conversations')
        .update({
          'last_message': preview,
          'last_message_sender_id': message.senderId,
          'last_message_time': message.createdAt.toIso8601String(),
          if (unreadColumn != null) unreadColumn: unread,
          'updated_at': message.createdAt.toIso8601String(),
        })
        .eq('id', chatId);

    // Drop a notification row for the recipient. The push trigger on that
    // table turns it into a device notification.
    if (recipientId.isNotEmpty) {
      try {
        final sender = await client
            .from('users')
            .select('full_name')
            .eq('id', message.senderId)
            .maybeSingle();
        await client.from('notifications').insert({
          'user_id': recipientId,
          'title': (sender?['full_name'] as String?)?.isNotEmpty == true
              ? sender!['full_name'] as String
              : 'New message',
          'body': preview,
          'type': 'message',
          'reference_id': chatId,
          'data': {'chatId': chatId, 'senderId': message.senderId},
          'is_read': false,
          'created_at': message.createdAt.toIso8601String(),
        });
      } catch (e) {
        // A failed notification must not lose the message.
        debugPrint('Could not create message notification: $e');
      }
    }
  }

  Future<void> markRead({
    required String chatId,
    required String userId,
  }) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final messages = _demoMessages[chatId];
      if (messages != null) {
        for (var i = 0; i < messages.length; i++) {
          final m = messages[i];
          if (m.senderId != userId && !m.isRead) {
            messages[i] = MessageModel(
              id: m.id,
              chatId: m.chatId,
              senderId: m.senderId,
              text: m.text,
              imageUrl: m.imageUrl,
              type: m.type,
              createdAt: m.createdAt,
              isRead: true,
            );
          }
        }
        _demoStreams[chatId]?.add(List.from(messages));
      }
      return;
    }

    await client
        .from('messages')
        .update({'is_read': true})
        .eq('conversation_id', chatId)
        .neq('sender_id', userId);

    // Also clear this side's badge on the conversation row — that's the value
    // the thread list and the Chat tab badge actually read.
    final unreadColumn = _unreadColumnFor(chatId, userId);
    if (unreadColumn != null) {
      await client
          .from('conversations')
          .update({unreadColumn: 0})
          .eq('id', chatId);
    }
  }

  Future<void> setTyping({
    required String chatId,
    required String userId,
    required bool isTyping,
  }) async {
    if (SupabaseService.isDemoMode || _client == null) return;
  }

  Stream<List<MessageModel>> streamMessages(String chatId) {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoStreams.putIfAbsent(
        chatId,
        () => StreamController<List<MessageModel>>.broadcast(),
      );
      _demoStreams[chatId]!.add(List.from(_demoMessages[chatId] ?? []));
      return _demoStreams[chatId]!.stream;
    }

    return client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', chatId)
        .map((list) {
          final msgs = list
              .map((d) => MessageModel.fromMap(d, id: d['id']))
              .toList();
          msgs.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          return msgs;
        });
  }

  Stream<List<ChatThread>> streamThreadsForUser(String userId) {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final threads = _demoThreads.values
          .where((t) => t.participantIds.contains(userId))
          .toList();
      return Stream.value(threads);
    }

    return client.from('conversations').stream(primaryKey: ['id']).map((list) {
      final threads = list
          .map((d) => ChatThread.fromMap(d, id: d['id']))
          .where((t) => t.participantIds.contains(userId))
          .toList();
      threads.sort((a, b) {
        final dtA = a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final dtB = b.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return dtB.compareTo(dtA);
      });
      return threads;
    });
  }
}
