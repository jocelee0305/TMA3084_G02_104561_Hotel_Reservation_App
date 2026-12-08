class AiException implements Exception {
  AiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RateLimitException extends AiException {
  RateLimitException() : super('Too many requests. Please wait a moment.');
}
