import 'services/ai_service.dart';
import 'services/auth_service.dart';
import 'services/hotel_store.dart';
import 'services/reservation_store.dart';

/// Every outside service the app needs, in one place.
/// main.dart passes the Firebase versions. The tests pass fakes.
class AppServices {
  const AppServices({
    required this.auth,
    required this.hotels,
    required this.reservations,
    required this.ai,
  });

  final AuthService auth;
  final HotelStore hotels;
  final ReservationStore reservations;
  final AiService ai;
}
