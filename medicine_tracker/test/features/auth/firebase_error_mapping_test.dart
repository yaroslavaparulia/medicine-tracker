import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/data/auth_repository.dart';
import 'package:medicine_tracker/features/auth/data/firebase_auth_repository.dart';

void main() {
  group('mapFirebaseErrorCode', () {
    test('розпізнає помилки реєстрації', () {
      expect(
        FirebaseAuthRepository.mapFirebaseErrorCode('email-already-in-use'),
        AuthFailure.emailAlreadyInUse,
      );
      expect(
        FirebaseAuthRepository.mapFirebaseErrorCode('invalid-email'),
        AuthFailure.invalidEmail,
      );
      expect(
        FirebaseAuthRepository.mapFirebaseErrorCode('weak-password'),
        AuthFailure.weakPassword,
      );
    });

    test('усі помилки облікових даних зводяться до однієї причини', () {
      for (final code in [
        'user-not-found',
        'wrong-password',
        'invalid-credential',
      ]) {
        expect(
          FirebaseAuthRepository.mapFirebaseErrorCode(code),
          AuthFailure.wrongCredentials,
        );
      }
    });

    test('мережеві помилки Authentication та Firestore дають network', () {
      for (final code in [
        'network-request-failed',
        'unavailable',
        'deadline-exceeded',
      ]) {
        expect(
          FirebaseAuthRepository.mapFirebaseErrorCode(code),
          AuthFailure.network,
        );
      }
    });

    test('розпізнає блокування акаунта та надмірну кількість спроб', () {
      expect(
        FirebaseAuthRepository.mapFirebaseErrorCode('user-disabled'),
        AuthFailure.userDisabled,
      );
      expect(
        FirebaseAuthRepository.mapFirebaseErrorCode('too-many-requests'),
        AuthFailure.tooManyRequests,
      );
    });

    test('невідомий код дає unknown', () {
      expect(
        FirebaseAuthRepository.mapFirebaseErrorCode('something-else'),
        AuthFailure.unknown,
      );
      expect(
        FirebaseAuthRepository.mapFirebaseErrorCode(''),
        AuthFailure.unknown,
      );
    });
  });
}
