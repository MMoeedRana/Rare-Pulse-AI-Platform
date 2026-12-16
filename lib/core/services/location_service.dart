import 'package:geolocator/geolocator.dart';

import '../../data/models/geo_area.dart';

enum LocationStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  unavailable;

  String get label => switch (this) {
    granted => 'Allowed',
    denied => 'Not allowed',
    deniedForever => 'Blocked in system settings',
    serviceDisabled => 'Location services off',
    unavailable => 'Unavailable',
  };
}

/// Approximate-location access. Coordinates are only used on-device to pick
/// the nearest monitored area and are never stored or shared.
abstract class LocationService {
  Future<LocationStatus> status();
  Future<LocationStatus> request();
  Future<GeoArea?> nearestArea(List<GeoArea> areas);
  Future<void> openSettings();
}

class GeolocatorLocationService implements LocationService {
  static const _maxDistanceMeters = 30000.0;

  @override
  Future<LocationStatus> status() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationStatus.serviceDisabled;
      }
      return _map(await Geolocator.checkPermission());
    } catch (_) {
      return LocationStatus.unavailable;
    }
  }

  @override
  Future<LocationStatus> request() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationStatus.serviceDisabled;
      }
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      return _map(p);
    } catch (_) {
      return LocationStatus.unavailable;
    }
  }

  @override
  Future<GeoArea?> nearestArea(List<GeoArea> areas) async {
    final s = await request();
    if (s != LocationStatus.granted) return null;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
      GeoArea? best;
      var bestD = double.infinity;
      for (final a in areas) {
        final d = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          a.lat,
          a.lng,
        );
        if (d < bestD) {
          bestD = d;
          best = a;
        }
      }
      return bestD <= _maxDistanceMeters ? best : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }

  LocationStatus _map(LocationPermission p) => switch (p) {
    LocationPermission.always ||
    LocationPermission.whileInUse => LocationStatus.granted,
    LocationPermission.deniedForever => LocationStatus.deniedForever,
    LocationPermission.denied => LocationStatus.denied,
    LocationPermission.unableToDetermine => LocationStatus.unavailable,
  };
}
