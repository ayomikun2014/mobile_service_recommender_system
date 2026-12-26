import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/artisan_model.dart';
import '../models/portfolio_model.dart';
import '../models/review_model.dart';
import '../repositories/artisan_repository.dart';
import 'auth_provider.dart';
import 'core_providers.dart';

final artisanListProvider = StreamProvider<List<ArtisanModel>>((ref) {
  return ref.watch(artisanRepositoryProvider).watchApproved();
});

final artisanDetailProvider = FutureProvider.family<ArtisanModel?, String>((
  ref,
  id,
) async {
  return ref.watch(artisanRepositoryProvider).getById(id);
});

final artisanByUserIdProvider = FutureProvider.family<ArtisanModel?, String>((
  ref,
  userId,
) async {
  return ref.watch(artisanRepositoryProvider).getByUserId(userId);
});

final artisanSearchProvider =
    FutureProvider.family<List<ArtisanModel>, ArtisanSearchFilters>((
      ref,
      filters,
    ) async {
      return ref.watch(artisanRepositoryProvider).listAll(filters: filters);
    });

/// The signed-in artisan's own record — drives their dashboard stats.
///
/// Artisans are keyed by their user id on the shared table, so this works
/// whatever their approval status (unlike the approved-only list).
final myArtisanProfileProvider = Provider<ArtisanModel?>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null || user.uid.isEmpty) return null;
  return ref.watch(artisanDetailProvider(user.uid)).valueOrNull;
});

/// The same record as [myArtisanProfileProvider], but keeping the
/// loading/error distinction.
///
/// [myArtisanProfileProvider] collapses "still loading" and "no record" into
/// null, so the dashboard rendered a confident 0.0 rating and 0 earnings for
/// the first seconds after sign-in — telling an artisan they had earned
/// nothing. Screens that show figures should watch this and wait.
final myArtisanProfileAsyncProvider = Provider<AsyncValue<ArtisanModel?>>((
  ref,
) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null || user.uid.isEmpty) {
    return const AsyncValue<ArtisanModel?>.data(null);
  }
  return ref.watch(artisanDetailProvider(user.uid));
});

/// Real reviews for one artisan, read from the shared `reviews` table.
final artisanReviewsProvider = FutureProvider.family<List<ReviewModel>, String>(
  (ref, artisanId) async {
    return ref.read(reviewRepositoryProvider).listForArtisan(artisanId);
  },
);

/// Portfolio items for one artisan, from the shared `portfolio` table. Each
/// item may hold several photos.
final artisanPortfolioProvider =
    FutureProvider.family<List<PortfolioModel>, String>((ref, artisanId) async {
      return ref.read(portfolioRepositoryProvider).listForArtisan(artisanId);
    });
