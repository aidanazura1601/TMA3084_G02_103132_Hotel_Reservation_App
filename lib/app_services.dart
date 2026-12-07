import 'services/ai_service.dart';
import 'services/auth_service.dart';
import 'services/hotel_store.dart';
import 'services/location_service.dart';
import 'services/reservation_store.dart';

/// Every outside service the app needs, in one place.
/// main.dart passes the real versions. The tests pass fakes.
class AppServices {
  const AppServices({
    required this.auth,
    required this.hotels,
    required this.reservations,
    required this.ai,
    required this.location,
    this.mapTilerKey = '',
  });

  final AuthService auth;
  final HotelStore hotels;
  final ReservationStore reservations;
  final AiService ai;
  final LocationService location;

  /// From the .env file. Empty in tests, so no map tiles are downloaded.
  final String mapTilerKey;
}
