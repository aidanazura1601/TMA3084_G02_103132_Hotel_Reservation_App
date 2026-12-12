import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/services/hotel_store.dart';
import 'package:integration_test/integration_test.dart';

import '../test/fakes.dart';

/// Lab 8.1 integration test: the whole app runs on a device or emulator.
/// It uses the fake services, so no Firebase account, GPS or internet is needed.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('guest signs up, opens the map, picks a hotel and finds the '
      'nearest one', (tester) async {
    await tester.pumpWidget(
      HotelApp(services: fakeServices(hotels: FakeHotelStore(sampleHotels))),
    );
    await tester.pumpAndSettle();

    // 1. Welcome page.
    expect(find.text('Seaview Hotel'), findsOneWidget);
    await tapText(tester, 'New User Account');

    // 2. Sign up with valid details.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'tester@mail.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'secret1',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapText(tester, 'Create account');

    // 3. The app opens on the booking tab.
    expect(find.text('Book a Room'), findsOneWidget);

    // 4. Open the map and pick a hotel from the list.
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('Tap a hotel'), findsOneWidget);
    await tapText(tester, 'Family Garden Villa');
    expect(find.text('Selected: Family Garden Villa'), findsOneWidget);

    // 5. Locate me shows the nearest hotel (fake GPS near UNIMAS).
    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Nearest hotel: Seaview Samarahan Inn'),
      findsOneWidget,
    );
  });
}
