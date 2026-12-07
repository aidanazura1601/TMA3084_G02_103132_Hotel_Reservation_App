import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotels_page.dart';
import 'package:hotel_reservation_app/services/hotel_store.dart';

import 'fakes.dart';

Future<void> pumpHotels(WidgetTester t, FakeHotelStore store) async {
  t.view.physicalSize = const Size(800, 1600);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(home: HotelsPage(store: store)));
  await t.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  test('Hotel turns into a Firestore map and back', () {
    const hotel = Hotel(
      name: 'Test Inn',
      description: 'Nice',
      icon: 'villa',
      latitude: 1.5,
      longitude: 110.3,
    );
    final copy = Hotel.fromMap('id1', hotel.toMap());
    expect(copy.id, 'id1');
    expect(copy.name, 'Test Inn');
    expect(copy.icon, 'villa');
    expect(copy.latitude, 1.5);
    expect(copy.longitude, 110.3);
  });

  test('missing fields get safe defaults', () {
    final hotel = Hotel.fromMap('id2', {'latitude': 2});
    expect(hotel.name, '-');
    expect(hotel.icon, 'hotel');
    expect(hotel.latitude, 2.0);
    expect(hotel.longitude, unimasLongitude);
    expect(hotelIcon('unknown'), Icons.hotel);
  });

  test('latitude and longitude must be in range', () {
    expect(validateLatitude('1.46'), isNull);
    expect(validateLatitude('91'), isNotNull);
    expect(validateLatitude('abc'), isNotNull);
    expect(validateLongitude('110.4'), isNull);
    expect(validateLongitude('-181'), isNotNull);
  });

  testWidgets('Read: every hotel in the store is listed', (t) async {
    await pumpHotels(t, FakeHotelStore(sampleHotels));
    expect(find.text('Seaview Samarahan Inn'), findsOneWidget);
    expect(find.text('Family Garden Villa'), findsOneWidget);
    expect(find.text('Riverside Kuching Suites'), findsOneWidget);
  });

  testWidgets('empty store: Add sample hotels fills the list', (t) async {
    final store = FakeHotelStore();
    await pumpHotels(t, store);
    expect(find.text('No hotels yet.'), findsOneWidget);

    await t.tap(find.text('Add sample hotels'));
    await t.pumpAndSettle();
    expect(store.hotels, hasLength(3));
    expect(find.text('Family Garden Villa'), findsOneWidget);
  });

  testWidgets('Create: the dialog adds a new hotel', (t) async {
    final store = FakeHotelStore();
    await pumpHotels(t, store);

    await t.tap(find.text('Add hotel'));
    await t.pumpAndSettle();
    await t.enterText(field('Hotel name'), 'Batang Inn');
    await t.enterText(field('Description'), 'Quiet rooms by the river.');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    expect(store.hotels.single.name, 'Batang Inn');
    expect(find.text('Batang Inn'), findsOneWidget);
    expect(find.text('Batang Inn added'), findsOneWidget);
  });

  testWidgets('Create: an empty name is not saved', (t) async {
    final store = FakeHotelStore();
    await pumpHotels(t, store);
    await t.tap(find.text('Add hotel'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Please enter the hotel name'), findsOneWidget);
    expect(store.hotels, isEmpty);
  });

  testWidgets('Update: editing changes the name', (t) async {
    final store = FakeHotelStore(sampleHotels.take(1).toList());
    await pumpHotels(t, store);

    await t.tap(find.byTooltip('Edit Seaview Samarahan Inn'));
    await t.pumpAndSettle();
    await t.enterText(field('Hotel name'), 'Seaview Grand');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    expect(store.hotels.single.name, 'Seaview Grand');
    expect(find.text('Seaview Grand'), findsOneWidget);
  });

  testWidgets('Delete: confirming removes the hotel', (t) async {
    final store = FakeHotelStore(sampleHotels.take(1).toList());
    await pumpHotels(t, store);

    await t.tap(find.byTooltip('Delete Seaview Samarahan Inn'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();

    expect(store.hotels, isEmpty);
    expect(find.text('No hotels yet.'), findsOneWidget);
  });
}
