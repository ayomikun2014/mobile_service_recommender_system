import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/portfolio_model.dart';
import '../services/supabase_service.dart';

/// Reads and writes the `portfolio` table that both apps share, so work a
/// artisan posts here shows up in ArtisanHub and vice versa.
class PortfolioRepository {
  PortfolioRepository({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  final Uuid _uuid = const Uuid();
  final List<PortfolioModel> _demoItems = [];

  Future<List<PortfolioModel>> listForArtisan(String artisanId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return _demoItems.where((p) => p.artisanId == artisanId).toList();
    }

    final res = await client
        .from('portfolio')
        .select()
        .eq('artisan_id', artisanId)
        .order('created_at', ascending: false);

    return (res as List)
        .map((d) => PortfolioModel.fromMap(d, id: d['id'] as String?))
        .toList();
  }

  /// Saves one item. [imageUrls] must not be empty — a portfolio entry without
  /// a photo is not accepted.
  Future<PortfolioModel> add({
    required String artisanId,
    required String title,
    required String description,
    required List<String> imageUrls,
    String? categoryId,
  }) async {
    if (imageUrls.isEmpty) {
      throw Exception('A portfolio item needs at least one photo.');
    }

    final model = PortfolioModel(
      id: _uuid.v4(),
      artisanId: artisanId,
      title: title,
      description: description,
      imageUrl: imageUrls.first,
      imageUrls: imageUrls,
      categoryId: categoryId,
      createdAt: DateTime.now(),
    );

    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoItems.insert(0, model);
      return model;
    }

    await client.from('portfolio').insert(model.toMap());
    await _syncArtisanPortfolioUrls(artisanId);
    return model;
  }

  Future<void> delete(String id, String artisanId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoItems.removeWhere((p) => p.id == id);
      return;
    }

    await client.from('portfolio').delete().eq('id', id);
    await _syncArtisanPortfolioUrls(artisanId);
  }

  /// Mirrors the item photos onto `artisans.portfolio_urls`, which is what the
  /// artisan cards and detail headers in both apps read for their previews.
  Future<void> _syncArtisanPortfolioUrls(String artisanId) async {
    final client = _client;
    if (client == null) return;

    final items = await listForArtisan(artisanId);
    final urls = items.expand((p) => p.allImages).take(20).toList();

    await client
        .from('artisans')
        .update({
          'portfolio_urls': urls,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', artisanId);
  }
}
