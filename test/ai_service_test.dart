import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/features/ai_chat/ai_exceptions.dart';
import 'package:hotel_reservation_app/features/ai_chat/ai_service.dart';

void main() {
  group('exceptions', () {
    test('AiException shows its message', () {
      expect(AiException('Timed out.').toString(), 'Timed out.');
    });

    test('RateLimitException is an AiException with a clear message', () {
      final e = RateLimitException();
      expect(e, isA<AiException>());
      expect(e.message, 'Too many requests. Please wait a moment.');
    });
  });

  group('FakeAiService', () {
    test('returns the given reply', () async {
      expect(await FakeAiService(reply: 'Hi').ask('x'), 'Hi');
    });

    test('echoes the question when no reply is given', () async {
      expect(await FakeAiService().ask('Hello'), 'Fake answer: Hello');
    });

    test('throws the given error', () async {
      await expectLater(
        FakeAiService(error: AiException('Server error.')).ask('x'),
        throwsA(isA<AiException>()),
      );
    });
  });

  group('buildHotelContext', () {
    test('lists hotels with their rooms and prices', () async {
      final db = FakeFirebaseFirestore();
      final hotel = db.collection('hotels').doc('h1');
      await hotel.set({
        'name': 'My Inn',
        'city': 'Kota Samarahan',
        'description': 'A friendly hotel',
      });
      await hotel.collection('rooms').add({
        'type': 'Family Room',
        'pricePerNight': 180,
        'capacity': 4,
        'description': '2 queen beds',
      });

      final text = await buildHotelContext(db);

      expect(text, contains('Hotel: My Inn'));
      expect(text, contains('Kota Samarahan'));
      expect(text, contains('Room: Family Room'));
      expect(text, contains('RM 180 per night'));
    });

    test('is empty when there are no hotels', () async {
      expect(await buildHotelContext(FakeFirebaseFirestore()), isEmpty);
    });
  });
}
