import '../domain/auth_validators.dart';
import '../domain/user_role.dart';

/// Причини, з яких операція автентифікації могла не виконатися.
///
/// Текст для користувача зберігається разом із причиною: нова причина
/// додається одним елементом переліку, без зміни інших місць коду.
enum AuthFailure {
  emailAlreadyInUse('Акаунт з такою адресою вже існує'),
  invalidEmail('Некоректна адреса електронної пошти'),
  // Довжина береться з AuthValidators, щоб підказка й валідатор не різнилися.
  weakPassword(
    'Пароль надто простий. '
    'Використайте щонайменше ${AuthValidators.minPasswordLength} символів',
  ),
  // Свідомо не уточнюємо, що саме невірно: це захищає від перебору адрес.
  wrongCredentials('Невірна адреса або пароль'),
  userDisabled('Цей акаунт вимкнено'),
  tooManyRequests('Забагато спроб. Спробуйте пізніше'),
  network('Немає з’єднання з мережею. Перевірте інтернет'),
  notSignedIn('Потрібно увійти в акаунт'),
  unknown('Сталася помилка. Спробуйте ще раз');

  const AuthFailure(this.message);

  /// Повідомлення для користувача українською мовою.
  final String message;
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
