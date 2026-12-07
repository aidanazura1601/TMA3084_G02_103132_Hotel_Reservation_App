import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

/// The real LocationService (Lesson 10, slide 26).
class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationResult> locate() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return const LocationResult(LocationStatus.serviceOff);

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult(LocationStatus.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult(LocationStatus.deniedForever);
    }
    final position = await Geolocator.getCurrentPosition();
    return LocationResult(
      LocationStatus.granted,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
