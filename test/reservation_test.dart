import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

import 'fakes.dart';

Future<void> fillAndReserve(WidgetTester t, FakeReservationStore store) async {
  t.view.physicalSize = const Size(800, 2400);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: BookingFormPage(reservations: store, userId: 'uid-aida'),
    ),
  );
  await t.enterText(find.widgetWithText(TextFormField, 'Guest name'), 'Aida');
  await t.enterText(
    find.widgetWithText(TextFormField, 'Phone number'),
    '0123456789',
  );
  await t.tap(find.text('Choose check-in date'));
  await t.pumpAndSettle();
  await t.tap(find.text('OK'));
  await t.pumpAndSettle();
  await t.tap(find.text('Family'));
  await t.tap(
    find.widgetWithText(CheckboxListTile, 'I accept the hotel policy'),
  );
  await t.pump();
  await t.tap(find.text('Reserve'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a valid booking is saved to reservations', (t) async {
    final store = FakeReservationStore();
    await fillAndReserve(t, store);

    final saved = store.saved.single;
    expect(saved.userId, 'uid-aida');
    expect(saved.guestName, 'Aida');
    expect(saved.phone, '0123456789');
    expect(saved.room, 'family');
    expect(saved.guests, 2);
    expect(saved.toMap()['user_id'], 'uid-aida');
    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets('when saving fails the guest stays on the form', (t) async {
    final store = FakeReservationStore(fail: true);
    await fillAndReserve(t, store);

    expect(store.saved, isEmpty);
    expect(find.text('Could not save the booking. Try again.'), findsOneWidget);
    expect(find.text('Choose Your Room'), findsNothing);
  });
}
