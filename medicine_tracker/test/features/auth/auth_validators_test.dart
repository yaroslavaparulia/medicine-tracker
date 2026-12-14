import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/domain/auth_validators.dart';

void main() {
  group('AuthValidators.email', () {
    test('приймає коректну адресу', () {
      expect(AuthValidators.email('anna@example.com'), isNull);
    });

    test('ігнорує пробіли по краях', () {
      expect(AuthValidators.email('  anna@example.com  '), isNull);
    });

    test('відхиляє порожнє значення', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email(null), isNotNull);
    });

    test('відхиляє адреси без @ або домену', () {
      expect(AuthValidators.email('anna.example.com'), isNotNull);
      expect(AuthValidators.email('anna@example'), isNotNull);
      expect(AuthValidators.email('anna@'), isNotNull);
    });
  });

  group('AuthValidators.password', () {
    test('приймає пароль із 8 символів', () {
      expect(AuthValidators.password('12345678'), isNull);
    });

    test('відхиляє короткий і порожній пароль', () {
      expect(AuthValidators.password('1234567'), isNotNull);
      expect(AuthValidators.password(''), isNotNull);
      expect(AuthValidators.password(null), isNotNull);
    });

    test('відхиляє надто довгий пароль', () {
      expect(AuthValidators.password('a' * 129), isNotNull);
      expect(AuthValidators.password('a' * 128), isNull);
    });
  });

  group('AuthValidators.confirmPassword', () {
    test('приймає однакові паролі', () {
      expect(AuthValidators.confirmPassword('secret123', 'secret123'), isNull);
    });

    test('відхиляє різні та порожні паролі', () {
      expect(
        AuthValidators.confirmPassword('secret124', 'secret123'),
        isNotNull,
      );
      expect(AuthValidators.confirmPassword('', 'secret123'), isNotNull);
      expect(AuthValidators.confirmPassword(null, 'secret123'), isNotNull);
    });
  });
}
