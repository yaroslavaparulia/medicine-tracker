import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/data/demo_auth_repository.dart';
import 'package:medicine_tracker/features/auth/domain/user_role.dart';

void main() {
  group('DemoAuthRepository', () {
    test('зберігає та повертає роль', () async {
      final repository = DemoAuthRepository();

      expect(await repository.fetchRole(), isNull);
      await repository.setRole(UserRole.caregiver);

      expect(await repository.fetchRole(), UserRole.caregiver);
    });

    test('початкова роль передається через конструктор', () async {
      final repository = DemoAuthRepository(initialRole: UserRole.patient);

      expect(await repository.fetchRole(), UserRole.patient);
    });

    test('основні операції не кидають помилок', () async {
      final repository = DemoAuthRepository();

      await repository.register(
        email: 'demo@example.com',
        password: 'password1',
        consentAccepted: true,
      );
      await repository.signIn(email: 'demo@example.com', password: 'password1');
      await repository.sendPasswordReset('demo@example.com');
      await repository.signOut();

      expect(await repository.fetchRole(), isNull);
    });

    test('після виходу роль скидається для зміни ролі в демо', () async {
      final repository = DemoAuthRepository(initialRole: UserRole.patient);
      expect(await repository.fetchRole(), UserRole.patient);

      await repository.signOut();

      expect(await repository.fetchRole(), isNull);
      await repository.setRole(UserRole.caregiver);
      expect(await repository.fetchRole(), UserRole.caregiver);
    });
  });
}
