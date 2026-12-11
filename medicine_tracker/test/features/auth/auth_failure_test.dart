import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/data/auth_repository.dart';
import 'package:medicine_tracker/features/auth/domain/auth_validators.dart';

void main() {
  group('AuthFailure.weakPassword', () {
    test('використовує єдину константу довжини пароля', () {
      // Підказка у формі та повідомлення про помилку мають посилатися на
      // AuthValidators.minPasswordLength, а не на окреме «магічне» число.
      expect(
        AuthFailure.weakPassword.message,
        contains('${AuthValidators.minPasswordLength}'),
      );
    });
  });
}
