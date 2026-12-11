/// Валідатори полів форм автентифікації.
///
/// Кожен метод повертає текст помилки або `null`, якщо значення коректне
/// (формат, який очікує `TextFormField.validator`).
class AuthValidators {
  const AuthValidators._();

  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Введіть адресу електронної пошти';
    }
    if (!_emailPattern.hasMatch(text)) {
      return 'Некоректна адреса електронної пошти';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    // Пробіли не є змістовним паролем: перевіряємо не лише довжину, а й те,
    // що рядок містить хоч один непробільний символ (дефект, знайдений тестом).
    if (text.trim().isEmpty) {
      return 'Введіть пароль';
    }
    if (text.length < minPasswordLength) {
      return 'Пароль має містити щонайменше $minPasswordLength символів';
    }
    if (text.length > maxPasswordLength) {
      return 'Пароль має містити не більше $maxPasswordLength символів';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) {
      return 'Повторіть пароль';
    }
    if (value != original) {
      return 'Паролі не збігаються';
    }
    return null;
  }
}
