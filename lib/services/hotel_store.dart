import 'package:flutter/material.dart';

/// The icons a hotel can use. Firestore stores the key, not the icon.
const hotelIcons = <String, IconData>{
  'hotel': Icons.hotel,
  'apartment': Icons.apartment,
  'villa': Icons.villa,
  'cottage': Icons.cottage,
  'beach': Icons.beach_access,
};

IconData hotelIcon(String key) => hotelIcons[key] ?? Icons.hotel;

/// UNIMAS, Kota Samarahan: the default position for a new hotel.
const unimasLatitude = 1.4652;
const unimasLongitude = 110.4277;

/// One document in the `hotels` collection.
class Hotel {
  const Hotel({
    this.id = '',
    required this.name,
    required this.description,
    this.icon = 'hotel',
    this.latitude = unimasLatitude,
    this.longitude = unimasLongitude,
  });

  final String id;
  final String name;
  final String description;
  final String icon;
  final double latitude;
  final double longitude;

  Hotel copyWith({String? id}) => Hotel(
    id: id ?? this.id,
    name: name,
    description: description,
    icon: icon,
    latitude: latitude,
    longitude: longitude,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
    'icon': icon,
    'latitude': latitude,
    'longitude': longitude,
  };

  factory Hotel.fromMap(String id, Map<String, dynamic> data) => Hotel(
    id: id,
    name: (data['name'] ?? '-') as String,
    description: (data['description'] ?? '') as String,
    icon: (data['icon'] ?? 'hotel') as String,
    latitude: (data['latitude'] as num?)?.toDouble() ?? unimasLatitude,
    longitude: (data['longitude'] as num?)?.toDouble() ?? unimasLongitude,
  );
}

/// Three made-up hotels near UNIMAS, used to fill an empty list.
const sampleHotels = [
  Hotel(
    name: 'Seaview Samarahan Inn',
    description: 'Ten minutes from UNIMAS. From RM 120 a night.',
    icon: 'hotel',
    latitude: 1.4600,
    longitude: 110.4300,
  ),
  Hotel(
    name: 'Family Garden Villa',
    description: 'Two bedrooms and a garden. From RM 260 a night.',
    icon: 'villa',
    latitude: 1.4700,
    longitude: 110.4100,
  ),
  Hotel(
    name: 'Riverside Kuching Suites',
    description: 'Waterfront rooms in Kuching city. From RM 180 a night.',
    icon: 'apartment',
    latitude: 1.5580,
    longitude: 110.3470,
  ),
];

/// Create, read, update and delete hotels.
abstract class HotelStore {
  Stream<List<Hotel>> watchHotels();
  Future<void> add(Hotel hotel);
  Future<void> update(Hotel hotel);
  Future<void> delete(String id);
}
