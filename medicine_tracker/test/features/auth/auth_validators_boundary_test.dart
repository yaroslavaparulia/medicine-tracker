import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/domain/auth_validators.dart';

/// Unit-тести межових значень валідаторів (ЛР №8).
///
/// Кожен тест побудований за патерном AAA (Arrange-Act-Assert) і перевіряє
/// одну властивість. Назви мають формат should_[result]_when_[condition].
void main() {
  group('AuthValidators.email', () {
    test('should_return_null_when_email_is_valid', () {
      // Arrange
      const email = 'anna@example.com';

      // Act
      final result = AuthValidators.email(email);

      // Assert
      expect(result, isNull);
    });

    test('should_trim_spaces_when_email_has_surrounding_whitespace', () {
      // Arrange
      const email = '  anna@example.com  ';

      // Act
      final result = AuthValidators.email(email);

      // Assert
      expect(result, isNull);
    });

    test('should_return_error_when_email_is_empty', () {
      // Arrange
      const email = '';

      // Act
      final result = AuthValidators.email(email);

      // Assert
      expect(result, 'Введіть адресу електронної пошти');
    });

    test('should_return_error_when_email_has_no_at_sign', () {
      // Arrange
      const email = 'anna.example.com';

      // Act
      final result = AuthValidators.email(email);

      // Assert
      expect(result, 'Некоректна адреса електронної пошти');
    });
  });

  group('AuthValidators.password', () {
    test('should_accept_password_when_length_equals_minimum', () {
      // Arrange
      final password = '1'.padRight(AuthValidators.minPasswordLength, '1');

      // Act
      final result = AuthValidators.password(password);

      // Assert
      expect(result, isNull);
    });

    test('should_return_error_when_password_is_one_char_short', () {
      // Arrange
      final password = '1'.padRight(AuthValidators.minPasswordLength - 1, '1');

      // Act
      final result = AuthValidators.password(password);

      // Assert
      expect(result, contains('щонайменше 8'));
    });

    test('should_accept_password_when_length_equals_maximum', () {
      // Arrange
      final password = 'a'.padRight(AuthValidators.maxPasswordLength, 'a');

      // Act
      final result = AuthValidators.password(password);

      // Assert
      expect(result, isNull);
    });

    test('should_return_error_when_password_exceeds_maximum', () {
      // Arrange
      final password = 'a'.padRight(AuthValidators.maxPasswordLength + 1, 'a');

      // Act
      final result = AuthValidators.password(password);

      // Assert
      expect(result, contains('не більше 128'));
    });
  });

  group('AuthValidators.confirmPassword', () {
    test('should_return_null_when_passwords_match', () {
      // Arrange
      const original = 'securepass1';
      const confirmation = 'securepass1';

      // Act
      final result = AuthValidators.confirmPassword(confirmation, original);

      // Assert
      expect(result, isNull);
    });

    test('should_return_error_when_passwords_differ', () {
      // Arrange
      const original = 'securepass1';
      const confirmation = 'securepass2';

      // Act
      final result = AuthValidators.confirmPassword(confirmation, original);

      // Assert
      expect(result, 'Паролі не збігаються');
    });

    test('should_return_error_when_confirmation_is_empty', () {
      // Arrange
      const original = 'securepass1';
      const confirmation = '';

      // Act
      final result = AuthValidators.confirmPassword(confirmation, original);

      // Assert
      expect(result, 'Повторіть пароль');
    });
  });
}
