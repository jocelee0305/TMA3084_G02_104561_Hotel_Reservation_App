import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/features/auth/auth_messages.dart';

void main() {
  group('authErrorMessage', () {
    test('explains disabled email and password sign-in', () {
      expect(
        authErrorMessage('operation-not-allowed'),
        'Email/password sign-in is not enabled. Contact support.',
      );
    });

    test('explains disabled accounts and throttled attempts', () {
      expect(
        authErrorMessage('user-disabled'),
        'This account has been disabled. Contact support.',
      );
      expect(
        authErrorMessage('too-many-requests'),
        'Too many attempts. Wait a while and try again.',
      );
    });

    test('retains the invalid-credentials message', () {
      expect(
        authErrorMessage('invalid-credential'),
        'Email or password is incorrect.',
      );
    });
  });
}
