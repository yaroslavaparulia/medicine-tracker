import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/data/auth_repository.dart';
import 'package:medicine_tracker/features/auth/domain/user_role.dart';

void main() {
  group('UserRole.fromName', () {
    test('повертає роль за збереженим значенням', () {
      expect(UserRole.fromName('patient'), UserRole.patient);
      expect(UserRole.fromName('caregiver'), UserRole.caregiver);
    });

    test('повертає null для порожнього або невідомого значення', () {
      expect(UserRole.fromName(null), isNull);
      expect(UserRole.fromName('admin'), isNull);
    });

    test('кожна роль має назву й опис', () {
      for (final role in UserRole.values) {
        expect(role.title, isNotEmpty);
        expect(role.description, isNotEmpty);
      }
    });

    test('значення, що зберігаються в базі, не змінюються', () {
      // Ці рядки записуються в Firestore й перевіряються в firestore.rules,
      // тому перейменування елементів enum зламає правила безпеки.
      expect(UserRole.patient.name, 'patient');
      expect(UserRole.caregiver.name, 'caregiver');
    });
  });

  group('AuthFailure.message', () {
    test('кожна помилка має повідомлення для користувача', () {
      for (final failure in AuthFailure.values) {
        expect(failure.message, isNotEmpty);
      }
    });
  });
}
