import 'dart:math' as math;

import 'hotel_store.dart';

/// What happened when the app asked for the user's position.
enum LocationStatus { granted, denied, deniedForever, serviceOff }

class LocationResult {
  const LocationResult(this.status, {this.latitude, this.longitude});

  final LocationStatus status;
  final double? latitude;
  final double? longitude;

  bool get granted =>
      status == LocationStatus.granted && latitude != null && longitude != null;
}

/// Reads the device GPS. The app uses Geolocator, the tests use a fake.
abstract class LocationService {
  Future<LocationResult> locate();
}

/// Distance in kilometres between two points (haversine formula).
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.sqrt(a));
}

/// The hotel closest to a point, with its distance in km.
({Hotel hotel, double km})? nearestHotel(
  List<Hotel> hotels,
  double latitude,
  double longitude,
) {
  ({Hotel hotel, double km})? best;
  for (final hotel in hotels) {
    final km = distanceKm(latitude, longitude, hotel.latitude, hotel.longitude);
    if (best == null || km < best.km) best = (hotel: hotel, km: km);
  }
  return best;
}
