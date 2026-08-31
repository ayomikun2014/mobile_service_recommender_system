import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';

/// Map view using [FlutterMap] (no Google Maps API key required).
/// Alternative: use `google_maps_flutter` with an API key for native Google Maps.
class MapScreen extends StatelessWidget {
  const MapScreen({
    super.key,
    this.artisanLat,
    this.artisanLng,
  });

  final double? artisanLat;
  final double? artisanLng;

  static const _defaultCenter = LatLng(5.6037, -0.1870); // Accra

  @override
  Widget build(BuildContext context) {
    final artisanPoint = artisanLat != null && artisanLng != null
        ? LatLng(artisanLat!, artisanLng!)
        : LatLng(5.6100, -0.1800);
    final center = artisanPoint;

    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: center,
          initialZoom: 13,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'mobile_service_recommender_system',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: _defaultCenter,
                width: 40,
                height: 40,
                child: const Icon(Icons.person_pin_circle, color: Colors.blue),
              ),
              Marker(
                point: artisanPoint,
                width: 40,
                height: 40,
                child: Icon(
                  Icons.handyman,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Blue pin: your location (demo). Teal: artisan.',
            style: AppTextStyles.caption(),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
