import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core_providers.dart';

final favoriteArtisanIdsProvider =
    StreamProvider.family<List<String>, String>((ref, clientId) {
  return ref
      .watch(favoriteRepositoryProvider)
      .watchArtisanIdsForClient(clientId);
});

final favoritesControllerProvider =
    Provider<FavoritesController>((ref) => FavoritesController(ref));

class FavoritesController {
  FavoritesController(this._ref);

  final Ref _ref;

  Future<void> toggle({
    required String clientId,
    required String artisanId,
  }) async {
    final repo = _ref.read(favoriteRepositoryProvider);
    final existing =
        await repo.find(clientId: clientId, artisanId: artisanId);
    if (existing != null) {
      await repo.remove(existing.id);
    } else {
      await repo.add(clientId: clientId, artisanId: artisanId);
    }
    _ref.invalidate(favoriteArtisanIdsProvider(clientId));
  }
}
