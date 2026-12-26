import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/client_model.dart';
import '../models/ranked_artisan.dart';
import 'auth_provider.dart';
import 'booking_provider.dart';
import 'core_providers.dart';
import 'favorite_provider.dart';

/// Ranks the real artisan catalogue for the signed-in client. This used to
/// rank against a hardcoded demo client, so the scores had nothing to do with
/// whoever was actually logged in.
final recommendationsForClientProvider = FutureProvider<List<RankedArtisan>>((
  ref,
) async {
  final me = ref.watch(authStateProvider).valueOrNull;
  if (me == null) return const [];

  final artisans = await ref.watch(artisanRepositoryProvider).listAll();
  final favorites = await ref.watch(favoriteArtisanIdsProvider(me.uid).future);

  // What the client has actually booked before, which is what the engine
  // treats as their preferred trades.
  final bookings =
      ref.watch(clientBookingsProvider(me.uid)).valueOrNull ?? const [];
  final bookedCategoryIds = bookings
      .map((b) => b.categoryId)
      .where((id) => id.isNotEmpty)
      .toSet()
      .toList();

  final client = ClientModel(
    userId: me.uid,
    preferredCategories: bookedCategoryIds,
    favoriteArtisanIds: favorites,
    latitude: me.latitude,
    longitude: me.longitude,
  );

  return ref
      .watch(recommendationEngineProvider)
      .recommendForClient(
        artisans: artisans,
        client: client,
        userLat: me.latitude,
        userLng: me.longitude,
        favoriteArtisanIds: favorites,
        bookedCategoryIds: bookedCategoryIds,
      );
});

final nearbyArtisansProvider =
    FutureProvider.family<List<RankedArtisan>, ({double lat, double lon})>((
      ref,
      coords,
    ) async {
      final artisans = await ref.watch(artisanRepositoryProvider).listAll();
      return ref
          .watch(recommendationEngineProvider)
          .nearbyArtisans(
            artisans: artisans,
            userLat: coords.lat,
            userLng: coords.lon,
          );
    });

final topRatedArtisansProvider = FutureProvider<List<RankedArtisan>>((
  ref,
) async {
  final artisans = await ref.watch(artisanRepositoryProvider).listAll();
  return ref
      .watch(recommendationEngineProvider)
      .topRated(artisans)
      .map((a) => RankedArtisan(artisan: a, score: a.averageRating / 5))
      .toList();
});

final mostBookedArtisansProvider = FutureProvider<List<RankedArtisan>>((
  ref,
) async {
  final artisans = await ref.watch(artisanRepositoryProvider).listAll();
  return ref
      .watch(recommendationEngineProvider)
      .mostBooked(artisans)
      .map((a) => RankedArtisan(artisan: a, score: a.totalBookings.toDouble()))
      .toList();
});

final recentlyActiveArtisansProvider = FutureProvider<List<RankedArtisan>>((
  ref,
) async {
  final artisans = await ref.watch(artisanRepositoryProvider).listAll();
  return ref
      .watch(recommendationEngineProvider)
      .recentlyActive(artisans)
      .map((a) => RankedArtisan(artisan: a, score: 1))
      .toList();
});

final newArtisansProvider = FutureProvider<List<RankedArtisan>>((ref) async {
  final artisans = await ref.watch(artisanRepositoryProvider).listAll();
  return ref
      .watch(recommendationEngineProvider)
      .newArtisans(artisans)
      .map((a) => RankedArtisan(artisan: a, score: 1))
      .toList();
});
