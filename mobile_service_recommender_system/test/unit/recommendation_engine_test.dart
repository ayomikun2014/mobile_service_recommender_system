import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_service_recommender_system/models/client_model.dart';
import 'package:mobile_service_recommender_system/services/demo_data.dart';
import 'package:mobile_service_recommender_system/services/recommendation_engine.dart';
import 'package:mobile_service_recommender_system/utils/geo_utils.dart';

void main() {
  const engine = RecommendationEngine();

  group('GeoUtils', () {
    test('haversine returns ~0 for same point', () {
      final d = GeoUtils.haversineDistanceKm(6.5, 3.3, 6.5, 3.3);
      expect(d, closeTo(0, 0.001));
    });

    test('proximity score decreases with distance', () {
      expect(GeoUtils.proximityScore(0), 1);
      expect(GeoUtils.proximityScore(25, maxKm: 50), 0.5);
      expect(GeoUtils.proximityScore(50, maxKm: 50), 0);
    });
  });

  group('RecommendationEngine', () {
    final artisans = DemoData.artisans;
    final client = DemoData.demoClient;

    test('recommendForClient returns ranked non-empty list', () {
      final ranked = engine.recommendForClient(
        artisans: artisans,
        client: client,
        userLat: DemoData.demoClientUser.latitude,
        userLng: DemoData.demoClientUser.longitude,
        preferredCategory: 'Electrician',
      );
      expect(ranked, isNotEmpty);
      for (var i = 0; i < ranked.length - 1; i++) {
        expect(ranked[i].score >= ranked[i + 1].score, isTrue);
      }
    });

    test('category preference boosts matching artisans', () {
      final ranked = engine.recommendForClient(
        artisans: artisans,
        client: client,
        userLat: 6.5095,
        userLng: 3.3711,
        preferredCategory: 'Electrician',
      );
      expect(ranked.first.artisan.categories, contains('Electrician'));
    });

    test('topRated sorts by rating', () {
      final top = engine.topRated(artisans, limit: 3);
      expect(top.first.averageRating >= top.last.averageRating, isTrue);
    });

    test('mostBooked sorts by bookings', () {
      final list = engine.mostBooked(artisans, limit: 3);
      expect(list.first.totalBookings >= list.last.totalBookings, isTrue);
    });

    test('nearbyArtisans filters by distance', () {
      final nearby = engine.nearbyArtisans(
        artisans: artisans,
        userLat: 6.5095,
        userLng: 3.3711,
        maxKm: 50,
      );
      expect(nearby, isNotEmpty);
      for (final item in nearby) {
        expect(item.distanceKm! <= 50, isTrue);
      }
    });

    test('suspended artisans are excluded', () {
      final suspended = artisans.first.copyWith(status: 'suspended');
      final ranked = engine.recommendForClient(
        artisans: [suspended],
        client: const ClientModel(userId: 'c1'),
        userLat: 6.5,
        userLng: 3.3,
      );
      expect(ranked, isEmpty);
    });
  });
}
