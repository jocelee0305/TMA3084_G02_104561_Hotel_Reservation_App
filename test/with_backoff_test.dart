import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/features/ai_chat/ai_exceptions.dart';
import 'package:hotel_reservation_app/features/ai_chat/with_backoff.dart';

void main() {
  test('retries after a rate limit and then succeeds', () async {
    var calls = 0;
    final result = await withBackoff(() async {
      calls++;
      if (calls < 3) throw RateLimitException();
      return 'ok';
    }, initialDelay: Duration.zero);
    expect(result, 'ok');
    expect(calls, 3);
  });

  test('gives up after the maximum retries', () async {
    var calls = 0;
    await expectLater(
      withBackoff(
        () async {
          calls++;
          throw RateLimitException();
        },
        retries: 3,
        initialDelay: Duration.zero,
      ),
      throwsA(isA<RateLimitException>()),
    );
    expect(calls, 4);
  });

  test('does not retry other errors', () async {
    var calls = 0;
    await expectLater(
      withBackoff(() async {
        calls++;
        throw AiException('Server error.');
      }, initialDelay: Duration.zero),
      throwsA(isA<AiException>()),
    );
    expect(calls, 1);
  });
}
