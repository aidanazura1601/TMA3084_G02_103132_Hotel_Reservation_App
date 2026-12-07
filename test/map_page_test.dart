import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/map_page.dart';
import 'package:hotel_reservation_app/services/hotel_store.dart';
import 'package:hotel_reservation_app/services/location_service.dart';

import 'fakes.dart';

Future<void> pumpMap(
  WidgetTester t, {
  List<Hotel> hotels = sampleHotels,
  FakeLocationService? location,
}) async {
  t.view.physicalSize = const Size(800, 1400);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: MapPage(
        store: FakeHotelStore(hotels),
        location: location ?? FakeLocationService(),
        mapTilerKey: '', // no tiles are downloaded in tests
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  group('distanceKm', () {
    test('the same point is 0 km', () {
      expect(distanceKm(1.4652, 110.4277, 1.4652, 110.4277), 0);
    });

    test('UNIMAS to Kuching city is about 13 km', () {
      final km = distanceKm(1.4652, 110.4277, 1.5580, 110.3470);
      expect(km, closeTo(13.7, 1.0));
    });
  });

  group('nearestHotel', () {
    test('no hotels gives null', () {
      expect(nearestHotel(const [], 1.46, 110.43), isNull);
    });

    test('picks the closest hotel to UNIMAS', () {
      final best = nearestHotel(sampleHotels, 1.4652, 110.4277)!;
      expect(best.hotel.name, 'Seaview Samarahan Inn');
      expect(best.km, lessThan(1));
    });
  });

  test('LocationResult is granted only with a position', () {
    expect(const LocationResult(LocationStatus.granted).granted, isFalse);
    expect(const LocationResult(LocationStatus.denied).granted, isFalse);
    expect(
      const LocationResult(
        LocationStatus.granted,
        latitude: 1,
        longitude: 2,
      ).granted,
      isTrue,
    );
  });

  testWidgets('the map lists every hotel and starts with Tap a hotel', (
    t,
  ) async {
    await pumpMap(t);
    expect(find.text('Hotel Map'), findsOneWidget);
    expect(find.text('Tap a hotel'), findsOneWidget);
    for (final hotel in sampleHotels) {
      expect(find.text(hotel.name), findsOneWidget);
    }
  });

  testWidgets('every map button has a tooltip', (t) async {
    await pumpMap(t);
    for (final tip in [
      'Locate me',
      'Back to FCSIT',
      'Zoom in',
      'Zoom out',
      'Rotate 45 degrees',
    ]) {
      expect(find.byTooltip(tip), findsOneWidget, reason: tip);
    }
  });

  testWidgets('tapping a hotel in the list selects it', (t) async {
    await pumpMap(t);
    await t.tap(find.text('Family Garden Villa'));
    await t.pumpAndSettle();
    expect(find.text('Selected: Family Garden Villa'), findsOneWidget);
  });

  testWidgets('zoom, rotate and back to FCSIT do not crash', (t) async {
    await pumpMap(t);
    for (final tip in ['Zoom in', 'Zoom out', 'Rotate 45 degrees', 'Back to FCSIT']) {
      await t.tap(find.byTooltip(tip));
      await t.pumpAndSettle();
    }
    expect(find.text('Tap a hotel'), findsOneWidget);
  });

  testWidgets('Locate me shows the nearest hotel message', (t) async {
    final gps = FakeLocationService();
    await pumpMap(t, location: gps);

    await t.tap(find.byTooltip('Locate me'));
    await t.pumpAndSettle();

    expect(gps.calls, 1);
    expect(
      find.textContaining('Nearest hotel: Seaview Samarahan Inn'),
      findsOneWidget,
    );
    expect(find.text('Selected: Seaview Samarahan Inn'), findsOneWidget);
  });

  testWidgets('Locate me with no hotels says so', (t) async {
    await pumpMap(t, hotels: const []);
    await t.tap(find.byTooltip('Locate me'));
    await t.pumpAndSettle();
    expect(
      find.text('No hotels yet. Add some in the Hotels tab.'),
      findsOneWidget,
    );
  });

  testWidgets('without a MapTiler key the map says the key is missing', (
    t,
  ) async {
    await pumpMap(t);
    expect(find.textContaining('Map key missing'), findsOneWidget);
  });

  group('issue #4: location permission denied', () {
    test('locationProblemMessage only speaks for denied cases', () {
      expect(locationProblemMessage(LocationStatus.denied), isNotNull);
      expect(locationProblemMessage(LocationStatus.deniedForever), isNotNull);
      expect(locationProblemMessage(LocationStatus.granted), isNull);
      expect(locationProblemMessage(LocationStatus.serviceOff), isNull);
    });

    testWidgets('denied: a message says permission is off', (t) async {
      await pumpMap(
        t,
        location: FakeLocationService(
          const LocationResult(LocationStatus.denied),
        ),
      );
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('location-problem')), findsOneWidget);
      expect(
        find.textContaining('Location permission is off'),
        findsOneWidget,
      );
      expect(find.textContaining('Nearest hotel'), findsNothing);
    });

    testWidgets('denied forever: a message says how to turn it on', (
      t,
    ) async {
      await pumpMap(
        t,
        location: FakeLocationService(
          const LocationResult(LocationStatus.deniedForever),
        ),
      );
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();

      expect(
        find.textContaining('Location permission is blocked'),
        findsOneWidget,
      );
      expect(find.textContaining('settings'), findsOneWidget);
    });

    testWidgets('denied: the hotel list still works', (t) async {
      await pumpMap(
        t,
        location: FakeLocationService(
          const LocationResult(LocationStatus.denied),
        ),
      );
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();
      await t.tap(find.text('Seaview Samarahan Inn'));
      await t.pumpAndSettle();

      expect(find.text('Selected: Seaview Samarahan Inn'), findsOneWidget);
    });

    testWidgets('granted: no permission message is shown', (t) async {
      await pumpMap(t);
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('location-problem')), findsNothing);
    });
  });
}
