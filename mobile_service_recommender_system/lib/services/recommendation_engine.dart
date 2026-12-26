import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/models/client_model.dart';
import 'package:mobile_service_recommender_system/models/ranked_artisan.dart';
import 'package:mobile_service_recommender_system/utils/geo_utils.dart';

/// Content-based recommendation engine (no collaborative filtering).
///
/// Score = category(0.25) + distance(0.20) + rating(0.20) + price(0.10)
///       + availability(0.10) + popularity(0.10) + preference(0.05)
class RecommendationEngine {
  const RecommendationEngine();

  List<RankedArtisan> recommendForClient({
    required List<ArtisanModel> artisans,
    required ClientModel client,
    double? userLat,
    double? userLng,
    String? preferredCategory,
    double? priceMin,
    double? priceMax,
    List<String> favoriteArtisanIds = const [],
    List<String> bookedCategoryIds = const [],
    double? budgetMin,
    double? budgetMax,
    double maxDistanceKm = AppConstants.maxNearbyDistanceKm,
  }) {
    final lat = userLat ?? AppConstants.defaultLatitude;
    final lng = userLng ?? AppConstants.defaultLongitude;
    final favorites = favoriteArtisanIds.isEmpty
        ? client.favoriteArtisanIds
        : favoriteArtisanIds;
    final minBudget = budgetMin ?? priceMin ?? client.preferredPriceMin;
    final maxBudget = budgetMax ?? priceMax ?? client.preferredPriceMax;

    final approved = artisans
        .where(
          (a) => a.status == AppConstants.artisanStatusApproved || a.isApproved,
        )
        .where((a) => a.status != AppConstants.artisanStatusSuspended)
        .toList();

    if (approved.isEmpty) return [];

    final maxBookings = approved
        .map((a) => a.totalBookings)
        .fold<int>(0, (a, b) => a > b ? a : b);

    final ranked = <RankedArtisan>[];

    for (final artisan in approved) {
      final distance = haversineDistanceKm(
        lat,
        lng,
        artisan.latitude,
        artisan.longitude,
      );
      if (distance > maxDistanceKm) continue;

      final categoryScore = _categoryScore(
        artisan,
        client,
        preferredCategory,
        bookedCategoryIds,
      );
      final distanceScore = distanceProximityScore(
        distance,
        maxKm: maxDistanceKm,
      );
      final ratingScore = (artisan.averageRating / 5).clamp(0.0, 1.0);
      final priceScore = _priceScore(artisan.basePrice, minBudget, maxBudget);
      final availabilityScore = artisan.isAvailable ? 1.0 : 0.2;
      final popularityScore = maxBookings == 0
          ? 0.0
          : artisan.totalBookings / maxBookings;
      final preferenceScore = _preferenceScore(artisan, client, favorites);

      final score =
          AppConstants.weightCategory * categoryScore +
          AppConstants.weightDistance * distanceScore +
          AppConstants.weightRating * ratingScore +
          AppConstants.weightPrice * priceScore +
          AppConstants.weightAvailability * availabilityScore +
          AppConstants.weightPopularity * popularityScore +
          AppConstants.weightPreference * preferenceScore;

      ranked.add(
        RankedArtisan(artisan: artisan, score: score, distanceKm: distance),
      );
    }

    ranked.sort((a, b) => b.score.compareTo(a.score));
    return ranked;
  }

  List<RankedArtisan> nearbyArtisans({
    required List<ArtisanModel> artisans,
    required double userLat,
    required double userLng,
    double maxKm = AppConstants.maxNearbyDistanceKm,
  }) {
    final list =
        artisans
            .where(
              (a) =>
                  (a.isApproved ||
                      a.status == AppConstants.artisanStatusApproved) &&
                  a.status != AppConstants.artisanStatusSuspended,
            )
            .map((a) {
              final d = haversineDistanceKm(
                userLat,
                userLng,
                a.latitude,
                a.longitude,
              );
              return RankedArtisan(
                artisan: a,
                score: distanceProximityScore(d, maxKm: maxKm),
                distanceKm: d,
              );
            })
            .where((r) => (r.distanceKm ?? maxKm) <= maxKm)
            .toList()
          ..sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));
    return list;
  }

  List<ArtisanModel> topRated(List<ArtisanModel> artisans, {int limit = 10}) {
    final list =
        artisans
            .where(
              (a) =>
                  a.isApproved ||
                  a.status == AppConstants.artisanStatusApproved,
            )
            .toList()
          ..sort((a, b) {
            final byRating = b.averageRating.compareTo(a.averageRating);
            if (byRating != 0) return byRating;
            return b.totalReviews.compareTo(a.totalReviews);
          });
    return list.take(limit).toList();
  }

  List<ArtisanModel> mostBooked(List<ArtisanModel> artisans, {int limit = 10}) {
    final list =
        artisans
            .where(
              (a) =>
                  a.isApproved ||
                  a.status == AppConstants.artisanStatusApproved,
            )
            .toList()
          ..sort((a, b) => b.totalBookings.compareTo(a.totalBookings));
    return list.take(limit).toList();
  }

  List<ArtisanModel> recentlyActive(
    List<ArtisanModel> artisans, {
    int limit = 10,
  }) {
    final list =
        artisans
            .where(
              (a) =>
                  a.isApproved ||
                  a.status == AppConstants.artisanStatusApproved,
            )
            .toList()
          ..sort((a, b) => b.lastActiveAt.compareTo(a.lastActiveAt));
    return list.take(limit).toList();
  }

  List<ArtisanModel> newArtisans(
    List<ArtisanModel> artisans, {
    int limit = 10,
  }) {
    final list =
        artisans
            .where(
              (a) =>
                  a.isApproved ||
                  a.status == AppConstants.artisanStatusApproved,
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list.take(limit).toList();
  }

  double _categoryScore(
    ArtisanModel artisan,
    ClientModel client,
    String? preferredCategory,
    List<String> bookedCategoryIds,
  ) {
    if (preferredCategory != null &&
        preferredCategory.isNotEmpty &&
        artisan.categories.any(
          (c) => c.toLowerCase() == preferredCategory.toLowerCase(),
        )) {
      return 1;
    }
    if (bookedCategoryIds.isNotEmpty &&
        artisan.categories.any(bookedCategoryIds.contains)) {
      return 0.85;
    }
    if (client.preferredCategories.isEmpty) return 0.5;
    final overlap = artisan.categories
        .where((c) => client.preferredCategories.contains(c))
        .length;
    if (overlap == 0) return 0.15;
    return (overlap / client.preferredCategories.length).clamp(0.0, 1.0);
  }

  double _priceScore(double price, double? min, double? max) {
    if (min == null && max == null) return 0.7;
    final low = min ?? 0;
    final high = max ?? double.infinity;
    if (price >= low && price <= high) return 1;
    if (price < low) return 0.6;
    final over = price - high;
    return (1 - (over / (high + 1))).clamp(0.0, 0.5);
  }

  double _preferenceScore(
    ArtisanModel artisan,
    ClientModel client,
    List<String> favorites,
  ) {
    var score = 0.0;
    if (favorites.contains(artisan.userId)) score += 0.5;
    final searchHits = client.searchHistory
        .where(
          (s) =>
              artisan.businessName.toLowerCase().contains(s.toLowerCase()) ||
              artisan.categories.any(
                (c) => c.toLowerCase().contains(s.toLowerCase()),
              ),
        )
        .length;
    score += (searchHits / 5).clamp(0.0, 0.5);
    return score.clamp(0.0, 1.0);
  }
}
