import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import '../services/supabase_service.dart';

class UserRepository {
  UserRepository({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  final Map<String, UserModel> _demoUsers = {};

  Future<UserModel?> getById(String uid) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return _demoUsers[uid];
    }
    final res = await client.from('users').select().eq('id', uid).maybeSingle();
    if (res == null) return null;
    return UserModel.fromMap(res, id: res['id'] ?? uid);
  }

  Future<void> create(UserModel user) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoUsers[user.uid] = user;
      return;
    }
    await client.from('users').upsert(user.toMap());
  }

  Future<void> update(UserModel user) async {
    final data = user.toMap()
      ..['updated_at'] = DateTime.now().toIso8601String();
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoUsers[user.uid] = user.copyWith(updatedAt: DateTime.now());
      return;
    }
    await client.from('users').update(data).eq('id', user.uid);
  }

  Future<void> updateFcmToken(String userId, String token) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final u = _demoUsers[userId];
      if (u != null) {
        _demoUsers[userId] = u.copyWith(fcmToken: token);
      }
      return;
    }
    await client.from('users').update({'fcm_token': token}).eq('id', userId);

    // ArtisanLink and ArtisanHub are separate Android packages with separate
    // tokens, so `users.fcm_token` alone cannot serve both installs.
    try {
      await client.from('user_devices').upsert({
        'token': token,
        'user_id': userId,
        'app': 'artisanlink',
        'platform': 'android',
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Could not register device for push: $e');
    }
  }

  /// Drops the device token when the account signs out, so pushes for this
  /// account stop reaching a phone somebody else may now be using.
  Future<void> clearFcmToken(String userId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final u = _demoUsers[userId];
      if (u != null) {
        _demoUsers[userId] = u.copyWith(fcmToken: null);
      }
      return;
    }
    await client.from('users').update({'fcm_token': null}).eq('id', userId);

    try {
      await client
          .from('user_devices')
          .delete()
          .eq('user_id', userId)
          .eq('app', 'artisanlink');
    } catch (e) {
      debugPrint('Could not release device registration: $e');
    }
  }

  Stream<UserModel?> watchById(String uid) {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return Stream.value(_demoUsers[uid]);
    }
    return client.from('users').stream(primaryKey: ['id']).eq('id', uid).map((
      list,
    ) {
      if (list.isEmpty) return null;
      return UserModel.fromMap(list.first, id: list.first['id']);
    });
  }

  Future<List<UserModel>> listByRole(String role) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return _demoUsers.values.where((u) => u.role == role).toList();
    }
    final res = await client.from('users').select().eq('role', role);
    return (res as List).map((d) => UserModel.fromMap(d, id: d['id'])).toList();
  }
}
