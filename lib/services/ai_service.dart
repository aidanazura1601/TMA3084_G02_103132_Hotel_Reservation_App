/// One contract for every AI service (Lesson 09, slide 44).
abstract class AiService {
  Future<String> ask(String prompt);
}

/// A message the screen can show.
class AiException implements Exception {
  AiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// The special case for too many calls.
class RateLimitException extends AiException {
  RateLimitException() : super('Too many requests. Wait and try again.');
}
