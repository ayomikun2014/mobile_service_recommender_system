import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/favorite_model.dart';
import '../services/supabase_service.dart';

class FavoriteRepository {
  FavoriteRepository({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  final List<FavoriteModel> _demoFavorites = [];
  final Uuid _uuid = const Uuid();

  Future<FavoriteModel> add({
    required String clientId,
    required String artisanId,
    String artisanName = '',
    String? artisanLogo,
  }) async {
    final existing = await find(clientId: clientId, artisanId: artisanId);
    if (existing != null) return existing;

    final model = FavoriteModel(
      id: _uuid.v4(),
      clientId: clientId,
      artisanId: artisanId,
      artisanName: artisanName,
      artisanLogo: artisanLogo,
      createdAt: DateTime.now(),
    );

    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoFavorites.add(model);
      return model;
    }

    await client.from('favorites').upsert(model.toMap());
    return model;
  }

  Future<void> remove(String favoriteId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoFavorites.removeWhere((f) => f.id == favoriteId);
      return;
    }
    await client.from('favorites').delete().eq('id', favoriteId);
  }

  Future<FavoriteModel?> find({
    required String clientId,
    required String artisanId,
  }) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      try {
        return _demoFavorites.firstWhere(
          (f) => f.clientId == clientId && f.artisanId == artisanId,
        );
      } catch (_) {
        return null;
      }
    }
    final res = await client
        .from('favorites')
        .select()
        .eq('client_id', clientId)
        .eq('artisan_id', artisanId)
        .maybeSingle();
    if (res == null) return null;
    return FavoriteModel.fromMap(res, id: res['id']);
  }

  Future<List<FavoriteModel>> listForClient(String clientId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return _demoFavorites.where((f) => f.clientId == clientId).toList();
    }
    final res = await client
        .from('favorites')
        .select()
        .eq('client_id', clientId);
    final favorites = (res as List)
        .map((d) => FavoriteModel.fromMap(d, id: d['id']))
        .toList();

    return _withArtisanDetails(client, favorites);
  }

  /// Favourites saved from the companion app carry only the ids, since it
  /// doesn't cache the artisan's name/logo on the row. Fill those in from the
  /// shared `artisans` table so both apps render the same list properly.
  Future<List<FavoriteModel>> _withArtisanDetails(
    SupabaseClient client,
    List<FavoriteModel> favorites,
  ) async {
    final needsDetails = favorites
        .where((f) => f.artisanName.isEmpty)
        .map((f) => f.artisanId)
        .toSet()
        .toList();
    if (needsDetails.isEmpty) return favorites;

    try {
      final rows = await client
          .from('artisans')
          .select('id, business_name, full_name, photo_url')
          .inFilter('id', needsDetails);

      final byId = {for (final r in rows as List) r['id'] as String: r};

      return favorites.map((f) {
        final row = byId[f.artisanId];
        if (row == null) return f;
        final name = (row['business_name'] as String?)?.isNotEmpty == true
            ? row['business_name'] as String
            : (row['full_name'] as String? ?? '');
        return f.copyWith(
          artisanName: name,
          artisanLogo: f.artisanLogo ?? row['photo_url'] as String?,
        );
      }).toList();
    } catch (_) {
      // Enrichment is best-effort — never fail the favourites list over it.
      return favorites;
    }
  }

  Stream<List<String>> watchArtisanIdsForClient(String clientId) {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return Stream.value(
        _demoFavorites
            .where((f) => f.clientId == clientId)
            .map((f) => f.artisanId)
            .toList(),
      );
    }
    return client
        .from('favorites')
        .stream(primaryKey: ['id'])
        .eq('client_id', clientId)
        .map((list) => list.map((d) => d['artisan_id'] as String).toList());
  }
}
