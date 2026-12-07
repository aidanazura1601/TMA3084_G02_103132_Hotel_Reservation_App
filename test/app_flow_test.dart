import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_gate.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';

import 'fakes.dart';

Future<void> pumpGate(WidgetTester t, FakeAuthService auth) async {
  t.view.physicalSize = const Size(800, 2400);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(home: AuthGate(services: fakeServices(auth: auth))),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('signed out: the Welcome page shows both buttons', (t) async {
    await pumpGate(t, FakeAuthService());
    expect(find.text('Seaview Hotel'), findsOneWidget);
    expect(find.text('New User Account'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Login: signing in opens the booking tab', (t) async {
    final auth = FakeAuthService(accounts: {'aida@mail.com': 'secret1'});
    await pumpGate(t, auth);

    await t.tap(find.text('Login'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'Email'), 'aida@mail.com');
    await t.enterText(find.widgetWithText(TextFormField, 'Password'), 'secret1');
    await t.tap(find.text('Sign in'));
    await t.pumpAndSettle();

    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('New User Account opens the sign up form', (t) async {
    await pumpGate(t, FakeAuthService());
    await t.tap(find.text('New User Account'));
    await t.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Confirm Password'), findsOneWidget);
  });

  testWidgets('Profile shows the email, and Sign out returns to Welcome', (
    t,
  ) async {
    final auth = FakeAuthService(
      signedIn: const AppUser(uid: 'abc123', email: 'aida@mail.com'),
    );
    await pumpGate(t, auth);

    await t.tap(find.text('Profile'));
    await t.pumpAndSettle();
    expect(find.text('aida@mail.com'), findsOneWidget);
    expect(find.text('abc123'), findsOneWidget);

    await t.tap(find.text('Sign out'));
    await t.pumpAndSettle();
    expect(find.text('New User Account'), findsOneWidget);
  });
}
