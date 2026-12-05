import '../domain/user_role.dart';

/// Причини, з яких операція автентифікації могла не виконатися.
enum AuthFailure {
  emailAlreadyInUse,
  invalidEmail,
  weakPassword,
  wrongCredentials,
  userDisabled,
  tooManyRequests,
  network,
  notSignedIn,
  unknown;

  /// Повідомлення для користувача українською мовою.
  String get message {
    switch (this) {
      case AuthFailure.emailAlreadyInUse:
        return 'Акаунт з такою адресою вже існує';
      case AuthFailure.invalidEmail:
        return 'Некоректна адреса електронної пошти';
      case AuthFailure.weakPassword:
        return 'Пароль надто простий. Використайте щонайменше 8 символів';
      case AuthFailure.wrongCredentials:
        // Свідомо не уточнюємо, що саме невірно: це захищає від перебору адрес.
        return 'Невірна адреса або пароль';
      case AuthFailure.userDisabled:
        return 'Цей акаунт вимкнено';
      case AuthFailure.tooManyRequests:
        return 'Забагато спроб. Спробуйте пізніше';
      case AuthFailure.network:
        return 'Немає з’єднання з мережею. Перевірте інтернет';
      case AuthFailure.notSignedIn:
        return 'Потрібно увійти в акаунт';
      case AuthFailure.unknown:
        return 'Сталася помилка. Спробуйте ще раз';
    }
  }
}

/// Помилка автентифікації, яку може показати інтерфейс.
class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException(${failure.name})';
}

/// Контракт доступу до автентифікації та профілю користувача.
///
/// Інтерфейс відокремлює екрани від Firebase, тому екрани можна тестувати
/// з підміненою реалізацією.
abstract class AuthRepository {
  /// Створює обліковий запис і профіль користувача із записом згоди на
  /// обробку даних. Роль на цьому етапі ще не вибрана.
  Future<void> register({
    required String email,
    required String password,
    required bool consentAccepted,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> sendPasswordReset(String email);

  /// Роль поточного користувача або `null`, якщо вона ще не вибрана.
  Future<UserRole?> fetchRole();

  Future<void> setRole(UserRole role);

  Future<void> signOut();
}
