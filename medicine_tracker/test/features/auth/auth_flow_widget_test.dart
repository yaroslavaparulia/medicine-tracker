import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/data/auth_repository.dart';
import 'package:medicine_tracker/features/auth/domain/user_role.dart';
import 'package:medicine_tracker/features/auth/presentation/login_screen.dart';
import 'package:medicine_tracker/features/auth/presentation/registration_screen.dart';
import 'package:medicine_tracker/features/auth/presentation/role_selection_screen.dart';
import 'package:medicine_tracker/features/home/home_placeholder.dart';

import 'support/fake_auth_repository.dart';

/// Widget-тести сценаріїв автентифікації (ЛР №8).
///
/// Зовнішня залежність `AuthRepository` підмінена [FakeAuthRepository], тому
/// тести швидкі, ізольовані та не потребують Firebase (принцип FIRST).
void main() {
  Widget app(Widget screen) => MaterialApp(home: screen);

  Future<void> fillLogin(
    WidgetTester tester, {
    String email = 'anna@example.com',
    String password = 'securepass1',
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
  }

  Future<void> fillRegistration(
    WidgetTester tester, {
    String email = 'anna@example.com',
    String password = 'securepass1',
    String confirmation = 'securepass1',
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.enterText(find.byType(TextFormField).at(2), confirmation);
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    final button = find.widgetWithText(FilledButton, label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  group('LoginScreen', () {
    testWidgets('should_show_validation_errors_when_form_is_empty', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(LoginScreen(repository: repository)));

      // Act
      await tester.tap(find.widgetWithText(FilledButton, 'Увійти'));
      await tester.pump();

      // Assert
      expect(find.text('Введіть адресу електронної пошти'), findsOneWidget);
      expect(find.text('Введіть пароль'), findsOneWidget);
      expect(repository.signInCalls, 0);
    });

    testWidgets(
      'should_open_role_selection_when_sign_in_succeeds_without_role',
      (tester) async {
        // Arrange
        final repository = FakeAuthRepository();
        await tester.pumpWidget(app(LoginScreen(repository: repository)));
        await fillLogin(tester);

        // Act
        await tapButton(tester, 'Увійти');

        // Assert
        expect(find.text('Оберіть свою роль'), findsOneWidget);
        expect(repository.signInCalls, 1);
      },
    );

    testWidgets('should_open_home_when_sign_in_succeeds_and_role_is_known', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository()..storedRole = UserRole.caregiver;
      await tester.pumpWidget(app(LoginScreen(repository: repository)));
      await fillLogin(tester);

      // Act
      await tapButton(tester, 'Увійти');

      // Assert
      expect(find.text('Ви увійшли як: Родич / опікун'), findsOneWidget);
    });

    testWidgets('should_show_error_when_sign_in_fails', (tester) async {
      // Arrange
      final repository = FakeAuthRepository()
        ..signInFailure = AuthFailure.wrongCredentials;
      await tester.pumpWidget(app(LoginScreen(repository: repository)));
      await fillLogin(tester);

      // Act
      await tapButton(tester, 'Увійти');

      // Assert
      expect(find.text('Невірна адреса або пароль'), findsOneWidget);
      expect(find.text('Оберіть свою роль'), findsNothing);
    });

    testWidgets('should_show_loading_indicator_when_sign_in_is_pending', (
      tester,
    ) async {
      // Arrange
      final repository = _GatedAuthRepository();
      await tester.pumpWidget(app(LoginScreen(repository: repository)));
      await fillLogin(tester);

      // Act
      await tester.tap(find.widgetWithText(FilledButton, 'Увійти'));
      await tester.pump();

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Act: завершуємо запит
      repository.gate.complete();
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Оберіть свою роль'), findsOneWidget);
    });

    testWidgets('should_show_snackbar_when_password_reset_succeeds', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(LoginScreen(repository: repository)));
      await tester.enterText(
        find.byType(TextFormField).first,
        'anna@example.com',
      );

      // Act
      await tester.tap(find.text('Забули пароль?'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      // Assert
      expect(repository.resetCalls, 1);
      expect(find.textContaining('Якщо акаунт існує'), findsOneWidget);
    });

    testWidgets('should_show_email_error_when_reset_email_is_invalid', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(LoginScreen(repository: repository)));
      await tester.enterText(find.byType(TextFormField).first, 'not-an-email');

      // Act
      await tester.tap(find.text('Забули пароль?'));
      await tester.pump();

      // Assert
      expect(find.text('Некоректна адреса електронної пошти'), findsOneWidget);
      expect(repository.resetCalls, 0);
    });

    testWidgets(
      'should_hide_account_existence_when_reset_returns_wrong_credentials',
      (tester) async {
        // Arrange
        final repository = FakeAuthRepository()
          ..resetFailure = AuthFailure.wrongCredentials;
        await tester.pumpWidget(app(LoginScreen(repository: repository)));
        await tester.enterText(
          find.byType(TextFormField).first,
          'unknown@example.com',
        );

        // Act
        await tester.tap(find.text('Забули пароль?'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 700));

        // Assert
        expect(find.textContaining('Якщо акаунт існує'), findsOneWidget);
        expect(find.text('Невірна адреса або пароль'), findsNothing);
      },
    );

    testWidgets('should_open_registration_when_create_account_is_pressed', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(LoginScreen(repository: repository)));

      // Act
      await tester.tap(find.widgetWithText(TextButton, 'Створити акаунт'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Реєстрація'), findsOneWidget);
    });
  });

  group('RegistrationScreen', () {
    testWidgets('should_show_consent_error_when_consent_is_not_checked', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(RegistrationScreen(repository: repository)));
      await fillRegistration(tester);

      // Act
      await tapButton(tester, 'Зареєструватися');

      // Assert
      expect(
        find.text('Для реєстрації потрібна згода на обробку даних'),
        findsOneWidget,
      );
      expect(repository.registerCalls, 0);
    });

    testWidgets('should_show_error_when_passwords_differ', (tester) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(RegistrationScreen(repository: repository)));
      await fillRegistration(tester, confirmation: 'anotherpass1');

      // Act
      await tapButton(tester, 'Зареєструватися');

      // Assert
      expect(find.text('Паролі не збігаються'), findsOneWidget);
      expect(repository.registerCalls, 0);
    });

    testWidgets('should_open_role_selection_when_registration_succeeds', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(RegistrationScreen(repository: repository)));
      await fillRegistration(tester);

      // Act
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tapButton(tester, 'Зареєструватися');

      // Assert
      expect(find.text('Оберіть свою роль'), findsOneWidget);
      expect(repository.registerCalls, 1);
      expect(repository.lastConsent, isTrue);
    });

    testWidgets('should_show_server_error_when_registration_fails', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository()
        ..registerFailure = AuthFailure.emailAlreadyInUse;
      await tester.pumpWidget(app(RegistrationScreen(repository: repository)));
      await fillRegistration(tester);

      // Act
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tapButton(tester, 'Зареєструватися');

      // Assert
      expect(find.text('Акаунт з такою адресою вже існує'), findsOneWidget);
    });

    testWidgets('should_open_login_when_back_to_login_is_pressed', (
      tester,
    ) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(RegistrationScreen(repository: repository)));

      // Act
      await tester.tap(find.widgetWithText(TextButton, 'Уже є акаунт? Увійти'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Вхід'), findsOneWidget);
    });
  });

  group('RoleSelectionScreen', () {
    testWidgets('should_open_home_when_role_is_selected', (tester) async {
      // Arrange
      final repository = FakeAuthRepository();
      await tester.pumpWidget(app(RoleSelectionScreen(repository: repository)));

      // Act
      await tapButton(tester, 'Літня людина');

      // Assert
      expect(find.text('Ви увійшли як: Літня людина'), findsOneWidget);
      expect(repository.setRoleCalls, 1);
      expect(repository.storedRole, UserRole.patient);
    });

    testWidgets('should_show_error_when_role_save_fails', (tester) async {
      // Arrange
      final repository = FakeAuthRepository()
        ..roleFailure = AuthFailure.network;
      await tester.pumpWidget(app(RoleSelectionScreen(repository: repository)));

      // Act
      await tapButton(tester, 'Родич / опікун');

      // Assert
      expect(
        find.text('Немає з’єднання з мережею. Перевірте інтернет'),
        findsOneWidget,
      );
      expect(repository.storedRole, isNull);
    });
  });

  group('HomePlaceholder', () {
    testWidgets('should_open_login_when_sign_out_is_pressed', (tester) async {
      // Arrange
      final repository = FakeAuthRepository()..storedRole = UserRole.patient;
      await tester.pumpWidget(
        app(HomePlaceholder(role: UserRole.patient, repository: repository)),
      );

      // Act
      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Вхід'), findsOneWidget);
      expect(repository.signOutCalls, 1);
    });
  });
}

/// Репозиторій, який дозволяє утримувати `signIn` незавершеним, щоб перевірити
/// стан завантаження (Arrange: керований Completer).
class _GatedAuthRepository extends FakeAuthRepository {
  final Completer<void> gate = Completer<void>();

  @override
  Future<void> signIn({required String email, required String password}) async {
    await gate.future;
    return super.signIn(email: email, password: password);
  }
}
