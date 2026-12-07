import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_page.dart';
import 'package:hotel_reservation_app/services/ai_service.dart';

import 'fakes.dart';

Future<void> ask(WidgetTester t, AiService s, {String text = 'Hi'}) async {
  await t.pumpWidget(MaterialApp(home: AiPage(service: s)));
  await t.enterText(find.byType(TextField), text);
  await t.tap(find.text('Ask'));
  await t.pumpAndSettle();
}

/// An AI that waits until the test lets it answer.
class SlowAiService implements AiService {
  final completer = Completer<String>();

  @override
  Future<String> ask(String prompt) => completer.future;
}

void main() {
  testWidgets('empty: shows a hint before any question', (t) async {
    await t.pumpWidget(
      MaterialApp(home: AiPage(service: FakeAiService(answer: 'x'))),
    );
    expect(find.text('Ask a question to begin.'), findsOneWidget);
  });

  testWidgets('success: the answer is shown', (t) async {
    final ai = FakeAiService(answer: 'Hello from Gemini');
    await ask(t, ai, text: 'Which hotel is cheapest?');
    expect(find.text('Hello from Gemini'), findsOneWidget);
    expect(ai.prompts, ['Which hotel is cheapest?']);
  });

  testWidgets('error: the message is shown with Try again', (t) async {
    await ask(t, FakeAiService(error: AiException('Boom')));
    expect(find.text('Boom'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('timeout: the timeout message is shown', (t) async {
    await ask(t, FakeAiService(error: AiException('Timed out.')));
    expect(find.text('Timed out.'), findsOneWidget);
  });

  testWidgets('rate limit: asks the user to wait', (t) async {
    await ask(t, FakeAiService(error: RateLimitException()));
    expect(find.text('Too many requests. Wait and try again.'), findsOneWidget);
  });

  testWidgets('unknown error: no red screen, a friendly message', (t) async {
    await ask(t, FakeAiService(error: StateError('bug')));
    expect(find.text('Something went wrong.'), findsOneWidget);
  });

  testWidgets('blank question: the AI is not called', (t) async {
    final ai = FakeAiService(answer: 'x');
    await ask(t, ai, text: '   ');
    expect(find.text('Type a question first.'), findsOneWidget);
    expect(ai.prompts, isEmpty);
  });

  testWidgets('loading: shows Thinking and locks the Ask button', (t) async {
    final ai = SlowAiService();
    await t.pumpWidget(MaterialApp(home: AiPage(service: ai)));
    await t.enterText(find.byType(TextField), 'Hi');
    await t.tap(find.text('Ask'));
    await t.pump();

    expect(find.text('Thinking...'), findsOneWidget);
    final button = t.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Ask'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(button.onPressed, isNull);

    ai.completer.complete('Done');
    await t.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('a suggestion chip fills in the question', (t) async {
    final ai = FakeAiService(answer: 'ok');
    await t.pumpWidget(MaterialApp(home: AiPage(service: ai)));
    await t.tap(find.text('Plan a 2-day trip in Kuching'));
    await t.tap(find.text('Ask'));
    await t.pumpAndSettle();
    expect(ai.prompts, ['Plan a 2-day trip in Kuching']);
  });
}
