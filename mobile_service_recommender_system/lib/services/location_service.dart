import 'dart:async';



import 'package:geocoding/geocoding.dart';

import 'package:geolocator/geolocator.dart';



import '../constants/app_constants.dart';



class LocationService {

  StreamController<Position>? _positionController;



  Future<bool> requestPermission() async {

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {

      permission = await Geolocator.requestPermission();

    }

    return permission == LocationPermission.always ||

        permission == LocationPermission.whileInUse;

  }



  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();



  Future<Position> getCurrentPosition() async {

    final enabled = await isServiceEnabled();

    if (!enabled) {

      throw Exception('Location is turned off. Turn it on in your device settings to continue.');

    }

    final granted = await requestPermission();

    if (!granted) {

      throw Exception('This app needs permission to use your location.');

    }

    return Geolocator.getCurrentPosition(

      locationSettings: const LocationSettings(

        accuracy: LocationAccuracy.high,

      ),

    );

  }



  Future<String?> reverseGeocode(double latitude, double longitude) async {

    try {

      final placemarks = await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isEmpty) return null;

      final p = placemarks.first;

      final parts = [

        p.street,

        p.subLocality,

        p.locality,

        p.administrativeArea,

      ].whereType<String>().where((e) => e.isNotEmpty).toList();

      if (parts.isEmpty) return p.country;

      return parts.join(', ');

    } catch (_) {

      return null;

    }

  }



  Stream<Position> streamPosition({Duration interval = const Duration(seconds: 30)}) {

    _positionController?.close();

    _positionController = StreamController<Position>.broadcast();



    Geolocator.getPositionStream(

      locationSettings: LocationSettings(

        accuracy: LocationAccuracy.medium,

        distanceFilter: 50,

        timeLimit: interval,

      ),

    ).listen(

      _positionController!.add,

      onError: _positionController!.addError,

    );



    return _positionController!.stream;

  }



  Position get defaultPosition => Position(

        latitude: AppConstants.defaultLatitude,

        longitude: AppConstants.defaultLongitude,

        timestamp: DateTime.now(),

        accuracy: 0,

        altitude: 0,

        altitudeAccuracy: 0,

        heading: 0,

        headingAccuracy: 0,

        speed: 0,

        speedAccuracy: 0,

      );



  void dispose() {

    _positionController?.close();

  }

}

