import 'dart:math' as math;

import 'package:mobile_service_recommender_system/constants/app_constants.dart';

/// Geographic calculations and nearby filtering.
abstract final class GeoUtils {
  static const double _earthRadiusKm = 6371.0;

  /// Haversine distance between two WGS84 points in kilometers.
  static double distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  /// Initial bearing from point 1 to point 2 in degrees (0–360).
  static double bearingDegrees(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final phi1 = _toRadians(lat1);
    final phi2 = _toRadians(lat2);
    final deltaLambda = _toRadians(lon2 - lon1);
    final y = math.sin(deltaLambda) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);
    final theta = math.atan2(y, x);
    return (_toDegrees(theta) + 360) % 360;
  }

  /// Returns items whose latitude/longitude are within [maxDistanceKm] of
  /// [originLat]/[originLon]. Each item must expose lat/lon via [getLat] and
  /// [getLon].
  static List<T> filterNearby<T>({
    required List<T> items,
    required double originLat,
    required double originLon,
    required double Function(T item) getLat,
    required double Function(T item) getLon,
    double maxDistanceKm = AppConstants.maxNearbyDistanceKm,
  }) {
    final capped = maxDistanceKm.clamp(0.0, AppConstants.maxNearbyDistanceKm);
    return items.where((item) {
      final lat = getLat(item);
      final lon = getLon(item);
      if (lat == 0 && lon == 0) return false;
      return distanceKm(originLat, originLon, lat, lon) <= capped;
    }).toList();
  }

  /// Sorts items by ascending distance from origin.
  static List<T> sortByDistance<T>({
    required List<T> items,
    required double originLat,
    required double originLon,
    required double Function(T item) getLat,
    required double Function(T item) getLon,
  }) {
    final withDistance = items.map((item) {
      return (
        item: item,
        distance: distanceKm(
          originLat,
          originLon,
          getLat(item),
          getLon(item),
        ),
      );
    }).toList();
    withDistance.sort((a, b) => a.distance.compareTo(b.distance));
    return withDistance.map((e) => e.item).toList();
  }

  /// Attaches distance in km to each item for recommendation scoring.
  static Map<T, double> distanceMap<T>({
    required List<T> items,
    required double originLat,
    required double originLon,
    required double Function(T item) getLat,
    required double Function(T item) getLon,
  }) {
    return {
      for (final item in items)
        item: distanceKm(
          originLat,
          originLon,
          getLat(item),
          getLon(item),
        ),
    };
  }

  static bool isWithinRadius({
    required double originLat,
    required double originLon,
    required double targetLat,
    required double targetLon,
    required double radiusKm,
  }) {
    return distanceKm(originLat, originLon, targetLat, targetLon) <= radiusKm;
  }

  static double haversineDistanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) =>
      distanceKm(lat1, lon1, lat2, lon2);

  static double proximityScore(double distanceKmValue, {double maxKm = 50}) {
    if (distanceKmValue <= 0) return 1;
    if (distanceKmValue >= maxKm) return 0;
    return 1 - (distanceKmValue / maxKm);
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;

  static double _toDegrees(double radians) => radians * 180 / math.pi;
}

double haversineDistanceKm(
  double lat1,
  double lon1,
  double lat2,
  double lon2,
) =>
    GeoUtils.haversineDistanceKm(lat1, lon1, lat2, lon2);

double distanceProximityScore(double distanceKm, {double maxKm = 50}) =>
    GeoUtils.proximityScore(distanceKm, maxKm: maxKm);
