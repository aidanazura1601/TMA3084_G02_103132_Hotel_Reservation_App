import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel_store.dart';
import 'reservation_store.dart';

/// The `hotels` collection in Cloud Firestore.
class FirestoreHotelStore implements HotelStore {
  FirestoreHotelStore({FirebaseFirestore? db})
    : _hotels = (db ?? FirebaseFirestore.instance).collection('hotels');

  final CollectionReference<Map<String, dynamic>> _hotels;

  @override
  Stream<List<Hotel>> watchHotels() => _hotels
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs) Hotel.fromMap(doc.id, doc.data()),
        ],
      );

  @override
  Future<void> add(Hotel hotel) =>
      _hotels.add({...hotel.toMap(), 'created_at': FieldValue.serverTimestamp()});

  @override
  Future<void> update(Hotel hotel) => _hotels.doc(hotel.id).update(hotel.toMap());

  @override
  Future<void> delete(String id) => _hotels.doc(id).delete();
}

/// The `reservations` collection in Cloud Firestore.
class FirestoreReservationStore implements ReservationStore {
  FirestoreReservationStore({FirebaseFirestore? db})
    : _reservations = (db ?? FirebaseFirestore.instance).collection(
        'reservations',
      );

  final CollectionReference<Map<String, dynamic>> _reservations;

  @override
  Future<void> save(Reservation reservation) => _reservations.add({
    ...reservation.toMap(),
    'created_at': FieldValue.serverTimestamp(),
  });
}
