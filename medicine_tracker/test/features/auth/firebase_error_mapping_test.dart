import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/data/auth_repository.dart';
import 'package:medicine_tracker/features/auth/data/firebase_auth_repository.dart';

void main() {
  group('mapFirebaseErrorCode', () {
    test('розпізнає помилки реєстрації', () {
      expect(mapFirebaseErrorCode('email-already-in-use'), AuthFailure.emailAlreadyInUse);
      expect(mapFirebaseErrorCode('invalid-email'), AuthFailure.invalidEmail);
      expect(mapFirebaseErrorCode('weak-password'), AuthFailure.weakPassword);
    });

    test('усі помилки облікових даних зводяться до однієї причини', () {
      for (final code in ['user-not-found', 'wrong-password', 'invalid-credential']) {
        expect(mapFirebaseErrorCode(code), AuthFailure.wrongCredentials);
      }
    });

    test('мережеві помилки Authentication та Firestore дають network', () {
      for (final code in ['network-request-failed', 'unavailable', 'deadline-exceeded']) {
        expect(mapFirebaseErrorCode(code), AuthFailure.network);
      }
    });

    test('розпізнає блокування акаунта та надмірну кількість спроб', () {
      expect(mapFirebaseErrorCode('user-disabled'), AuthFailure.userDisabled);
      expect(mapFirebaseErrorCode('too-many-requests'), AuthFailure.tooManyRequests);
    });

    test('невідомий код дає unknown', () {
      expect(mapFirebaseErrorCode('something-else'), AuthFailure.unknown);
      expect(mapFirebaseErrorCode(''), AuthFailure.unknown);
    });
  });
}
