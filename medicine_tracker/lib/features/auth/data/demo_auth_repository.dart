import '../domain/user_role.dart';
import 'auth_repository.dart';

/// Підмінна автентифікація для демо-режиму без Firebase.
///
/// Дозволяє відкрити застосунок і показати функціонал на будь-якому
/// пристрої, зокрема на Windows, де Firebase може бути не налаштований.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository({UserRole? initialRole}) : _role = initialRole;

  UserRole? _role;

  @override
  Future<void> register({
    required String email,
    required String password,
    required bool consentAccepted,
  }) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<UserRole?> fetchRole() async => _role;

  @override
  Future<void> setRole(UserRole role) async {
    _role = role;
  }

  @override
  Future<void> signOut() async {
    // Після виходу роль скидається, щоб у демо-режимі можна було
    // перейти на екран вибору ролі й підключитися як опікун.
    _role = null;
  }
}
