import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'core_providers.dart';

final currentPositionProvider = FutureProvider<Position>((ref) async {
  return ref.watch(locationServiceProvider).getCurrentPosition();
});

final positionStreamProvider = StreamProvider<Position>((ref) {
  return ref.watch(locationServiceProvider).streamPosition();
});

final reverseGeocodeProvider =
    FutureProvider.family<String?, ({double lat, double lon})>((ref, coords) {
      return ref
          .watch(locationServiceProvider)
          .reverseGeocode(coords.lat, coords.lon);
    });

final locationPermissionProvider = FutureProvider<bool>((ref) async {
  return ref.watch(locationServiceProvider).requestPermission();
});
