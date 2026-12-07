import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

/// The Gemini model. Change it with `--dart-define=GEMINI_MODEL=name`.
const geminiModel = String.fromEnvironment(
  'GEMINI_MODEL',
  defaultValue: 'gemini-3.5-flash-lite',
);

/// Calls Gemini through Firebase AI Logic. No API key is stored in the app.
class FirebaseAiService implements AiService {
  final _model = FirebaseAI.googleAI().generativeModel(
    model: geminiModel,
    systemInstruction: Content.system(
      'You are the friendly assistant of Seaview Hotel, a hotel booking app '
      'for guests near UNIMAS, Kota Samarahan, Sarawak. '
      'Answer in at most four short sentences.',
    ),
  );

  @override
  Future<String> ask(String prompt) async {
    try {
      final response = await _model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 20));
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) throw AiException('No answer.');
      return text;
    } on TimeoutException {
      throw AiException('Timed out.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(e.message);
    }
  }
}
