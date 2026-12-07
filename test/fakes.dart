import 'dart:async';

import 'package:hotel_reservation_app/app_services.dart';
import 'package:hotel_reservation_app/services/ai_service.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';
import 'package:hotel_reservation_app/services/hotel_store.dart';
import 'package:hotel_reservation_app/services/location_service.dart';
import 'package:hotel_reservation_app/services/reservation_store.dart';

/// A fake sign in service: no Firebase, no internet.
class FakeAuthService implements AuthService {
  FakeAuthService({Map<String, String>? accounts, AppUser? signedIn})
    : _accounts = accounts ?? {},
      _user = signedIn;

  final Map<String, String> _accounts;
  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  void _set(AppUser? user) {
    _user = user;
    _changes.add(user);
  }

  @override
  Stream<AppUser?> authStateChanges() => _changes.stream;

  @override
  AppUser? get currentUser => _user;

  @override
  Future<void> register(String email, String password) async {
    if (_accounts.containsKey(email)) {
      throw AuthException(authErrorMessage('email-already-in-use'));
    }
    _accounts[email] = password;
    _set(AppUser(uid: 'uid-$email', email: email));
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (_accounts[email] != password) {
      throw AuthException(authErrorMessage('invalid-credential'));
    }
    _set(AppUser(uid: 'uid-$email', email: email));
  }

  @override
  Future<void> signOut() async => _set(null);
}

/// An in-memory `hotels` collection.
class FakeHotelStore implements HotelStore {
  FakeHotelStore([List<Hotel> start = const []]) {
    for (final hotel in start) {
      _hotels.add(hotel.copyWith(id: 'h${_nextId++}'));
    }
  }

  final List<Hotel> _hotels = [];
  final _changes = StreamController<List<Hotel>>.broadcast();
  int _nextId = 1;

  List<Hotel> get hotels => List.unmodifiable(_hotels);

  void _emit() => _changes.add(List.of(_hotels));

  @override
  Stream<List<Hotel>> watchHotels() async* {
    yield List.of(_hotels);
    yield* _changes.stream;
  }

  @override
  Future<void> add(Hotel hotel) async {
    _hotels.add(hotel.copyWith(id: 'h${_nextId++}'));
    _emit();
  }

  @override
  Future<void> update(Hotel hotel) async {
    final index = _hotels.indexWhere((h) => h.id == hotel.id);
    _hotels[index] = hotel;
    _emit();
  }

  @override
  Future<void> delete(String id) async {
    _hotels.removeWhere((h) => h.id == id);
    _emit();
  }
}

/// An in-memory `reservations` collection.
class FakeReservationStore implements ReservationStore {
  FakeReservationStore({this.fail = false});

  final bool fail;
  final saved = <Reservation>[];

  @override
  Future<void> save(Reservation reservation) async {
    if (fail) throw Exception('offline');
    saved.add(reservation);
  }
}

/// Lesson 09, slide 59: a fake AI that answers or fails on demand.
class FakeAiService implements AiService {
  FakeAiService({this.answer = '', this.error});

  final String answer;
  final Object? error;
  final prompts = <String>[];

  @override
  Future<String> ask(String prompt) async {
    prompts.add(prompt);
    if (error != null) throw error!;
    return answer;
  }
}

/// A fake GPS that returns whatever the test asks for.
class FakeLocationService implements LocationService {
  FakeLocationService([this.result = const LocationResult(
    LocationStatus.granted,
    latitude: 1.4650,
    longitude: 110.4280,
  )]);

  final LocationResult result;
  int calls = 0;

  @override
  Future<LocationResult> locate() async {
    calls++;
    return result;
  }
}

AppServices fakeServices({
  FakeAuthService? auth,
  FakeHotelStore? hotels,
  FakeReservationStore? reservations,
  FakeAiService? ai,
  FakeLocationService? location,
}) => AppServices(
  auth: auth ?? FakeAuthService(),
  hotels: hotels ?? FakeHotelStore(),
  reservations: reservations ?? FakeReservationStore(),
  ai: ai ?? FakeAiService(answer: 'Hello'),
  location: location ?? FakeLocationService(),
);
