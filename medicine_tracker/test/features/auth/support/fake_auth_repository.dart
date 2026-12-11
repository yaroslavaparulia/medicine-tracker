import 'package:medicine_tracker/features/auth/data/auth_repository.dart';
import 'package:medicine_tracker/features/auth/domain/user_role.dart';

/// Підмінна реалізація [AuthRepository] для unit- і widget-тестів.
///
/// Дозволяє задати результат кожної операції та порахувати кількість
/// викликів, не звертаючись до Firebase (ізоляція зовнішньої залежності).
class FakeAuthRepository implements AuthRepository {
  AuthFailure? signInFailure;
  AuthFailure? registerFailure;
  AuthFailure? resetFailure;
  AuthFailure? roleFailure;

  UserRole? storedRole;

  int signInCalls = 0;
  int registerCalls = 0;
  int resetCalls = 0;
  int setRoleCalls = 0;
  int signOutCalls = 0;

  String? lastEmail;
  bool? lastConsent;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    lastEmail = email;
    final failure = signInFailure;
    if (failure != null) {
      throw AuthException(failure);
    }
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required bool consentAccepted,
  }) async {
    registerCalls++;
    lastEmail = email;
    lastConsent = consentAccepted;
    final failure = registerFailure;
    if (failure != null) {
      throw AuthException(failure);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    resetCalls++;
    lastEmail = email;
    final failure = resetFailure;
    if (failure != null) {
      throw AuthException(failure);
    }
  }

  @override
  Future<UserRole?> fetchRole() async => storedRole;

  @override
  Future<void> setRole(UserRole role) async {
    setRoleCalls++;
    final failure = roleFailure;
    if (failure != null) {
      throw AuthException(failure);
    }
    storedRole = role;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    storedRole = null;
  }
}
