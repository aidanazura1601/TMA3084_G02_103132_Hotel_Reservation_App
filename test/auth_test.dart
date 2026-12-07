import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/login_page.dart';
import 'package:hotel_reservation_app/register_page.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';
import 'package:hotel_reservation_app/validators.dart';

import 'fakes.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> pumpPage(WidgetTester t, Widget page) async {
  t.view.physicalSize = const Size(800, 1600);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(home: page));
}

void main() {
  group('validatePassword', () {
    test('empty', () {
      expect(validatePassword(''), 'Please enter your password');
      expect(validatePassword(null), 'Please enter your password');
    });
    test('too short', () {
      expect(validatePassword('12345'), 'Password must have at least 6 characters');
    });
    test('valid', () => expect(validatePassword('123456'), isNull));
  });

  group('validateConfirmPassword', () {
    test('empty', () {
      expect(validateConfirmPassword('', 'secret1'), 'Please confirm your password');
    });
    test('different', () {
      expect(validateConfirmPassword('secret2', 'secret1'), 'Passwords do not match');
    });
    test('same', () => expect(validateConfirmPassword('secret1', 'secret1'), isNull));
  });

  test('authErrorMessage gives one friendly sentence per code', () {
    expect(authErrorMessage('invalid-credential'), 'Email or password is incorrect.');
    expect(authErrorMessage('wrong-password'), 'Email or password is incorrect.');
    expect(authErrorMessage('email-already-in-use'),
        'An account already exists for this email.');
    expect(authErrorMessage('weak-password'), contains('too weak'));
    expect(authErrorMessage('invalid-email'), 'The email address is not valid.');
    expect(authErrorMessage('too-many-requests'), contains('Too many attempts'));
    expect(authErrorMessage('network-request-failed'), contains('No internet'));
    expect(authErrorMessage('???'), 'Something went wrong. Please try again.');
  });

  group('LoginPage', () {
    testWidgets('empty fields show both errors', (t) async {
      await pumpPage(t, LoginPage(auth: FakeAuthService()));
      await t.tap(find.text('Sign in'));
      await t.pump();
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('a bad email format is rejected', (t) async {
      await pumpPage(t, LoginPage(auth: FakeAuthService()));
      await t.enterText(field('Email'), 'aida-at-mail');
      await t.enterText(field('Password'), 'secret1');
      await t.tap(find.text('Sign in'));
      await t.pump();
      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('a wrong password shows one friendly message', (t) async {
      final auth = FakeAuthService(accounts: {'aida@mail.com': 'secret1'});
      await pumpPage(t, LoginPage(auth: auth));
      await t.enterText(field('Email'), 'aida@mail.com');
      await t.enterText(field('Password'), 'wrong12');
      await t.tap(find.text('Sign in'));
      await t.pumpAndSettle();
      expect(find.text('Email or password is incorrect.'), findsOneWidget);
      expect(auth.currentUser, isNull);
    });

    testWidgets('the right password signs the user in', (t) async {
      final auth = FakeAuthService(accounts: {'aida@mail.com': 'secret1'});
      await pumpPage(t, LoginPage(auth: auth));
      await t.enterText(field('Email'), 'aida@mail.com');
      await t.enterText(field('Password'), 'secret1');
      await t.tap(find.text('Sign in'));
      await t.pumpAndSettle();
      expect(auth.currentUser?.email, 'aida@mail.com');
    });

    testWidgets('the eye button shows the password', (t) async {
      await pumpPage(t, LoginPage(auth: FakeAuthService()));
      await t.tap(find.byTooltip('Show password'));
      await t.pump();
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });
  });

  group('RegisterPage', () {
    testWidgets('passwords that do not match are rejected', (t) async {
      final auth = FakeAuthService();
      await pumpPage(t, RegisterPage(auth: auth));
      await t.enterText(field('Email'), 'new@mail.com');
      await t.enterText(field('Password'), 'secret1');
      await t.enterText(field('Confirm Password'), 'secret2');
      await t.tap(find.text('Create account'));
      await t.pump();
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(auth.currentUser, isNull);
    });

    testWidgets('a short password is rejected', (t) async {
      await pumpPage(t, RegisterPage(auth: FakeAuthService()));
      await t.enterText(field('Email'), 'new@mail.com');
      await t.enterText(field('Password'), '123');
      await t.enterText(field('Confirm Password'), '123');
      await t.tap(find.text('Create account'));
      await t.pump();
      expect(find.text('Password must have at least 6 characters'), findsOneWidget);
    });

    testWidgets('an email already in use shows a message', (t) async {
      final auth = FakeAuthService(accounts: {'aida@mail.com': 'secret1'});
      await pumpPage(t, RegisterPage(auth: auth));
      await t.enterText(field('Email'), 'aida@mail.com');
      await t.enterText(field('Password'), 'secret1');
      await t.enterText(field('Confirm Password'), 'secret1');
      await t.tap(find.text('Create account'));
      await t.pumpAndSettle();
      expect(find.text('An account already exists for this email.'), findsOneWidget);
    });

    testWidgets('valid details create the account', (t) async {
      final auth = FakeAuthService();
      await pumpPage(t, RegisterPage(auth: auth));
      await t.enterText(field('Email'), 'new@mail.com');
      await t.enterText(field('Password'), 'secret1');
      await t.enterText(field('Confirm Password'), 'secret1');
      await t.tap(find.text('Create account'));
      await t.pumpAndSettle();
      expect(auth.currentUser?.email, 'new@mail.com');
    });
  });
}
