import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_service_recommender_system/utils/geo_utils.dart';

void main() {
  test('GeoUtils smoke test', () {
    final d = GeoUtils.haversineDistanceKm(6.5, 3.3, 6.5, 3.3);
    expect(d, closeTo(0, 0.001));
  });
}
