import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/data/demo_auth_repository.dart';
import 'package:medicine_tracker/features/auth/domain/user_role.dart';
import 'package:medicine_tracker/features/family/domain/family_link.dart';
import 'package:medicine_tracker/features/family/domain/reminder_alert.dart';
import 'package:medicine_tracker/features/health/data/demo_data.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';
import 'package:medicine_tracker/features/home/home_screen.dart';
import 'package:medicine_tracker/features/medicines/domain/intake_record.dart';

void main() {
  Future<MemoryHealthRepository> pumpHome(
    WidgetTester tester, {
    UserRole role = UserRole.patient,
    DateTime? now,
    MemoryHealthRepository? repository,
  }) async {
    final health = repository ?? MemoryHealthRepository();
    final auth = DemoAuthRepository(initialRole: role);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          role: role,
          repository: auth,
          healthRepository: health,
          clock: () => now ?? DateTime(2026, 5, 4, 7),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return health;
  }

  group('HomeScreen (літня людина)', () {
    testWidgets('показує порожній стан і додає демонстраційні ліки', (
      tester,
    ) async {
      final repository = await pumpHome(tester);

      expect(find.text('Ви увійшли як: Літня людина'), findsOneWidget);
      expect(find.text('На сьогодні прийомів немає'), findsOneWidget);

      await tester.tap(find.text('Додати демонстраційні ліки'));
      await tester.pumpAndSettle();

      expect(find.text('Метформін'), findsOneWidget);
      expect(find.text('Вітамін D'), findsOneWidget);
      expect(find.text('Аспірин'), findsOneWidget);
      expect(await repository.loadMedications(), hasLength(3));
    });

    testWidgets('показує нагадування та відмічає прийом одним дотиком', (
      tester,
    ) async {
      final repository = await _seededRepository();
      await pumpHome(
        tester,
        now: DateTime(2026, 5, 4, 8, 5),
        repository: repository,
      );

      expect(find.text('Час прийняти ліки'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Прийнято').first);
      await tester.pumpAndSettle();

      final intakes = await repository.loadIntakes();
      expect(intakes, hasLength(1));
      expect(intakes.single.status, IntakeStatus.taken);
      expect(find.text('Метформін: прийом відмічено'), findsOneWidget);
    });

    testWidgets('відкладає прийом через меню дій', (tester) async {
      final repository = await pumpHome(
        tester,
        now: DateTime(2026, 5, 4, 8, 5),
        repository: await _seededRepository(),
      );

      await tester.tap(find.byTooltip('Інші дії').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Відкласти на 10 хв'));
      await tester.pumpAndSettle();

      expect(find.text('Нагадаємо через 10 хвилин'), findsOneWidget);
      final intakes = await repository.loadIntakes();
      expect(intakes.single.status, IntakeStatus.snoozed);
      expect(intakes.single.snoozeUntil, DateTime(2026, 5, 4, 8, 15));
    });

    testWidgets('позначає прийом пропущеним через меню дій', (tester) async {
      final repository = await pumpHome(
        tester,
        now: DateTime(2026, 5, 4, 8, 5),
        repository: await _seededRepository(),
      );

      await tester.tap(find.byTooltip('Інші дії').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Позначити пропущеним'));
      await tester.pumpAndSettle();

      expect(find.text('Прийом позначено як пропущений'), findsOneWidget);
      expect(
        (await repository.loadIntakes()).single.status,
        IntakeStatus.skipped,
      );
    });

    testWidgets('відкриває екран самопочуття', (tester) async {
      await pumpHome(tester);

      await tester.tap(find.text('Записати'));
      await tester.pumpAndSettle();

      expect(find.text('Як ви почуваєтесь сьогодні?'), findsOneWidget);
    });

    testWidgets('відкриває історію та налаштування', (tester) async {
      await pumpHome(tester);

      await tester.tap(find.byTooltip('Історія та звіт'));
      await tester.pumpAndSettle();
      expect(find.text('Останні 7 днів'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Налаштування'));
      await tester.pumpAndSettle();
      expect(find.text('Розмір тексту'), findsOneWidget);
    });

    testWidgets('виходить на екран входу', (tester) async {
      await pumpHome(tester);

      await tester.tap(find.byTooltip('Вийти'));
      await tester.pumpAndSettle();

      expect(find.text('Увійти'), findsOneWidget);
    });
  });

  group('HomeScreen (опікун)', () {
    testWidgets('пропонує підключитися до пацієнта', (tester) async {
      await pumpHome(tester, role: UserRole.caregiver);

      expect(
        find.text('Підключіться до профілю літньої людини'),
        findsOneWidget,
      );

      await tester.tap(find.text('Підключитися за кодом'));
      await tester.pumpAndSettle();

      expect(find.text('Родинний доступ'), findsOneWidget);
    });

    testWidgets('показує пропущені прийоми та надсилає нагадування', (
      tester,
    ) async {
      final repository = await _seededRepository();
      await repository.saveFamilyLink(
        FamilyLink(
          code: '123456',
          patientName: 'Марія Іванівна',
          createdAt: DateTime(2026, 5, 4),
          caregiverName: 'Олена',
        ),
      );
      await pumpHome(
        tester,
        role: UserRole.caregiver,
        now: DateTime(2026, 5, 4, 10),
        repository: repository,
      );

      expect(find.text('Марія Іванівна'), findsOneWidget);
      expect(find.text('Пропущено прийомів: 1'), findsOneWidget);

      await tester.tap(find.text('Нагадати'));
      await tester.pumpAndSettle();

      expect(find.text('Нагадування надіслано пацієнту'), findsOneWidget);
      final alerts = await repository.loadReminderAlerts();
      expect(alerts, hasLength(1));
      expect(alerts.single.fromName, 'Олена');
      expect(alerts.single.message, contains('Метформін'));
    });

    testWidgets('пацієнт бачить нагадування від родича та прибирає його', (
      tester,
    ) async {
      final repository = await _seededRepository();
      await repository.saveFamilyLink(
        FamilyLink(
          code: '123456',
          patientName: 'Марія Іванівна',
          createdAt: DateTime(2026, 5, 4),
          caregiverName: 'Олена',
        ),
      );
      await repository.saveReminderAlert(
        ReminderAlert(
          id: 'alert-1',
          fromName: 'Олена',
          message: 'Не забудьте прийняти ліки: 08:00 · Метформін',
          createdAt: DateTime(2026, 5, 4, 10),
        ),
      );
      await pumpHome(
        tester,
        now: DateTime(2026, 5, 4, 10),
        repository: repository,
      );

      expect(find.text('Нагадування від Олена'), findsOneWidget);
      expect(find.text('Пропущено прийомів: 1'), findsOneWidget);

      await tester.tap(find.text('Зрозуміло'));
      await tester.pumpAndSettle();

      expect(await repository.loadReminderAlerts(), isEmpty);
      expect(find.text('Нагадування від Олена'), findsNothing);
    });

    testWidgets('у демо-режимі перемикає роль на опікуна', (tester) async {
      await pumpHome(tester);

      await tester.tap(find.byTooltip('Змінити роль (демо)'));
      await tester.pumpAndSettle();

      expect(find.text('Панель опікуна'), findsOneWidget);
      expect(
        find.text('Підключіться до профілю літньої людини'),
        findsOneWidget,
      );
    });
  });
}

Future<MemoryHealthRepository> _seededRepository() async {
  final repository = MemoryHealthRepository();
  await DemoData.seed(repository);
  return repository;
}
