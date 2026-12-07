/// One document in the `reservations` collection.
class Reservation {
  const Reservation({
    required this.userId,
    required this.guestName,
    required this.phone,
    required this.checkIn,
    required this.guests,
    required this.room,
    required this.breakfast,
  });

  final String userId;
  final String guestName;
  final String phone;
  final DateTime checkIn;
  final int guests;
  final String room;
  final bool breakfast;

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'guest_name': guestName,
    'phone': phone,
    'check_in': checkIn,
    'guests': guests,
    'room': room,
    'breakfast': breakfast,
  };
}

/// Saves a reservation. The app uses Firestore, the tests use a fake.
abstract class ReservationStore {
  Future<void> save(Reservation reservation);
}
