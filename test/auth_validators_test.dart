import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/core/validation/validators.dart';

void main() {
  group('validatePassword', () {
    test('empty password is rejected', () {
      expect(validatePassword(''), 'Please enter your password');
    });

    test('fewer than 6 characters is rejected', () {
      expect(
        validatePassword('12345'),
        'Password must have at least 6 characters',
      );
    });

    test('6 characters is accepted', () {
      expect(validatePassword('123456'), isNull);
    });
  });

  group('validateConfirmPassword', () {
    test('empty confirmation is rejected', () {
      expect(
        validateConfirmPassword('123456', ''),
        'Please confirm your password',
      );
    });

    test('different passwords are rejected', () {
      expect(
        validateConfirmPassword('123456', '654321'),
        'Passwords do not match',
      );
    });

    test('matching passwords are accepted', () {
      expect(validateConfirmPassword('123456', '123456'), isNull);
    });
  });
}
