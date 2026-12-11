import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/domain/auth_validators.dart';

/// Тести, згенеровані ШІ-асистентом для `AuthValidators` і відібрані після
/// критичного перегляду (ЛР №8, крок 4).
///
/// Прийнято лише ті кейси, які перевіряють реальні бізнес-правила проєкту.
/// Відхилені ідеї ШІ (перевірка наявності великої літери, цифри та спецсимволу)
/// не відповідають специфікації ЛР №6, тому не додані — інакше тести описували
/// б неіснуючу поведінку.
void main() {
  group('AI-generated email cases', () {
    test('should_accept_email_when_local_part_has_plus_tag', () {
      // Arrange
      const email = 'anna+medicine@example.com';

      // Act
      final result = AuthValidators.email(email);

      // Assert
      expect(result, isNull);
    });

    test('should_accept_email_when_domain_has_subdomain', () {
      // Arrange
      const email = 'anna@mail.example.com';

      // Act
      final result = AuthValidators.email(email);

      // Assert
      expect(result, isNull);
    });

    test('should_return_error_when_email_contains_inner_space', () {
      // Arrange
      const email = 'anna @example.com';

      // Act
      final result = AuthValidators.email(email);

      // Assert
      expect(result, isNotNull);
    });
  });

  group('AI-generated password cases', () {
    test('should_return_error_when_password_is_empty', () {
      // Arrange
      const password = '';

      // Act
      final result = AuthValidators.password(password);

      // Assert
      expect(result, 'Введіть пароль');
    });

    test('should_accept_password_when_it_contains_unicode_letters', () {
      // Arrange
      const password = 'пароль123';

      // Act
      final result = AuthValidators.password(password);

      // Assert
      expect(result, isNull);
    });

    test('should_return_error_when_password_contains_only_spaces', () {
      // Arrange: ШІ спершу описав 8 пробілів як коректний пароль, бо валідатор
      // перевіряв лише довжину. Під час критичного перегляду це визнано
      // дефектом: пароль із самих пробілів не має сенсу.
      const password = '        ';

      // Act
      final result = AuthValidators.password(password);

      // Assert
      expect(result, 'Введіть пароль');
    });
  });
}
