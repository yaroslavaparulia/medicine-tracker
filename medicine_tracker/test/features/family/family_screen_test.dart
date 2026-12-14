import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/domain/user_role.dart';
import 'package:medicine_tracker/features/family/data/family_invite_service.dart';
import 'package:medicine_tracker/features/family/domain/family_link.dart';
import 'package:medicine_tracker/features/family/presentation/family_screen.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';

Future<void> _pump(
  WidgetTester tester, {
  required MemoryHealthRepository repository,
  required UserRole role,
  FamilyInviteService? inviteService,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: FamilyScreen(
        repository: repository,
        role: role,
        inviteService: inviteService,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _OfflineInviteService implements FamilyInviteService {
  @override
  Future<FamilyLink?> find(String code) async => throw Exception('offline');

  @override
  Future<FamilyLink?> linkCaregiver(String code, String caregiverName) async =>
      throw Exception('offline');

  @override
  Future<void> publish(FamilyLink link) async => throw Exception('offline');

  @override
  Future<void> unlink(String code) async => throw Exception('offline');

  @override
  Future<void> unpublish(String code) async => throw Exception('offline');
}

void main() {
  group('FamilyScreen (літня людина)', () {
    testWidgets('створює код запрошення', (tester) async {
      final repository = MemoryHealthRepository();
      await _pump(tester, repository: repository, role: UserRole.patient);

      expect(find.text('Запросіть родича'), findsOneWidget);
      final createButton = find.text('Створити код запрошення');
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      final link = await repository.loadFamilyLink();
      expect(link, isNotNull);
      expect(link!.code, hasLength(6));
      expect(find.text(link.code), findsOneWidget);
      expect(find.text('Код ще не використано'), findsOneWidget);
    });

    testWidgets('відключає родича та створює новий код', (tester) async {
      final repository = MemoryHealthRepository();
      await repository.saveFamilyLink(
        FamilyLink(
          code: '123456',
          patientName: 'Марія',
          createdAt: DateTime(2026, 5, 4),
          caregiverName: 'Олена',
        ),
      );
      await _pump(tester, repository: repository, role: UserRole.patient);

      expect(find.text('Підключено: Олена'), findsOneWidget);

      await tester.tap(find.text('Відключити родича'));
      await tester.pumpAndSettle();
      expect(find.text('Код ще не використано'), findsOneWidget);
      expect((await repository.loadFamilyLink())!.isLinked, isFalse);

      await tester.tap(find.text('Створити новий код'));
      await tester.pumpAndSettle();
      expect((await repository.loadFamilyLink())!.code, isNot('123456'));
    });

    testWidgets('згенерований код підходить для підключення опікуна', (
      tester,
    ) async {
      final repository = MemoryHealthRepository();
      await _pump(tester, repository: repository, role: UserRole.patient);

      await tester.enterText(find.byType(TextField).first, 'Марія');
      final createButton = find.text('Створити код запрошення');
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      final code = (await repository.loadFamilyLink())!.code;
      expect(code, hasLength(6));

      await _pump(tester, repository: repository, role: UserRole.caregiver);
      await tester.enterText(find.byType(TextField).at(0), code);
      await tester.enterText(find.byType(TextField).at(1), 'Олена');
      final connectButton = find.text('Підключитися');
      await tester.ensureVisible(connectButton);
      await tester.tap(connectButton);
      await tester.pumpAndSettle();

      final link = await repository.loadFamilyLink();
      expect(link?.isLinked, isTrue);
      expect(link?.patientName, 'Марія');
      expect(link?.caregiverName, 'Олена');
    });
  });

  group('FamilyScreen (опікун)', () {
    testWidgets('відхиляє недійсний код', (tester) async {
      final repository = MemoryHealthRepository();
      await _pump(tester, repository: repository, role: UserRole.caregiver);

      await tester.enterText(find.byType(TextField).at(0), '111111');
      await tester.enterText(find.byType(TextField).at(1), 'Олена');
      await tester.tap(find.text('Підключитися'));
      await tester.pumpAndSettle();

      expect(
        find.text('Код недійсний. Попросіть пацієнта створити новий код.'),
        findsOneWidget,
      );
      expect(await repository.loadFamilyLink(), isNull);
    });

    testWidgets('вимагає ім’я опікуна', (tester) async {
      final repository = MemoryHealthRepository();
      await _pump(tester, repository: repository, role: UserRole.caregiver);

      await tester.enterText(find.byType(TextField).at(0), '123456');
      await tester.tap(find.text('Підключитися'));
      await tester.pumpAndSettle();

      expect(find.text('Вкажіть, як до вас звертатися'), findsOneWidget);
    });

    testWidgets('підключається за демонстраційним кодом', (tester) async {
      final repository = MemoryHealthRepository();
      await _pump(tester, repository: repository, role: UserRole.caregiver);

      await tester.enterText(find.byType(TextField).at(0), '123456');
      await tester.enterText(find.byType(TextField).at(1), 'Олена');
      await tester.tap(find.text('Підключитися'));
      await tester.pumpAndSettle();

      final link = await repository.loadFamilyLink();
      expect(link?.isLinked, isTrue);
      expect(link?.caregiverName, 'Олена');
      expect(await repository.loadMedications(), hasLength(3));
      expect(find.textContaining('Підключено як Олена'), findsOneWidget);
    });

    testWidgets('відхиляє код, що не збігається з наявним', (tester) async {
      final repository = MemoryHealthRepository();
      await repository.saveFamilyLink(
        FamilyLink(
          code: '654321',
          patientName: 'Марія',
          createdAt: DateTime(2026, 5, 4),
        ),
      );
      await _pump(tester, repository: repository, role: UserRole.caregiver);

      await tester.enterText(find.byType(TextField).at(0), '123456');
      await tester.enterText(find.byType(TextField).at(1), 'Олена');
      await tester.tap(find.text('Підключитися'));
      await tester.pumpAndSettle();

      expect(
        find.text('Код недійсний. Попросіть пацієнта створити новий код.'),
        findsOneWidget,
      );
    });

    testWidgets('від’єднується від пацієнта', (tester) async {
      final repository = MemoryHealthRepository();
      await repository.saveFamilyLink(
        FamilyLink(
          code: '123456',
          patientName: 'Марія',
          createdAt: DateTime(2026, 5, 4),
          caregiverName: 'Олена',
        ),
      );
      await _pump(tester, repository: repository, role: UserRole.caregiver);

      expect(find.textContaining('Підключено як Олена'), findsOneWidget);

      await tester.tap(find.text('Від’єднатися'));
      await tester.pumpAndSettle();

      expect(find.text('Підключення до пацієнта'), findsOneWidget);
      expect((await repository.loadFamilyLink())!.isLinked, isFalse);
    });
  });

  group('FamilyScreen (різні пристрої)', () {
    testWidgets('код пацієнта діє на іншому пристрої через спільне сховище', (
      tester,
    ) async {
      final invites = MemoryFamilyInviteService();

      // Пристрій пацієнта: власне локальне сховище.
      final patientDevice = MemoryHealthRepository();
      await _pump(
        tester,
        repository: patientDevice,
        role: UserRole.patient,
        inviteService: invites,
      );
      await tester.enterText(find.byType(TextField).first, 'Марія');
      final createButton = find.text('Створити код запрошення');
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      final code = (await patientDevice.loadFamilyLink())!.code;

      // Пристрій родича: інше локальне сховище, те саме спільне.
      final caregiverDevice = MemoryHealthRepository();
      await _pump(
        tester,
        repository: caregiverDevice,
        role: UserRole.caregiver,
        inviteService: invites,
      );
      await tester.enterText(find.byType(TextField).at(0), code);
      await tester.enterText(find.byType(TextField).at(1), 'Олена');
      final connectButton = find.text('Підключитися');
      await tester.ensureVisible(connectButton);
      await tester.tap(connectButton);
      await tester.pumpAndSettle();

      final linked = await caregiverDevice.loadFamilyLink();
      expect(linked?.isLinked, isTrue);
      expect(linked?.patientName, 'Марія');
      expect(linked?.caregiverName, 'Олена');

      // Пацієнт бачить підключення після оновлення зі спільного сховища.
      await _pump(
        tester,
        repository: patientDevice,
        role: UserRole.patient,
        inviteService: invites,
      );
      await tester.pumpAndSettle();
      expect(find.text('Підключено: Олена'), findsOneWidget);
    });

    testWidgets('публікує раніше створений локальний код під час відкриття', (
      tester,
    ) async {
      final invites = MemoryFamilyInviteService();
      final patientDevice = MemoryHealthRepository();
      const code = '654321';
      await patientDevice.saveFamilyLink(
        FamilyLink(
          code: code,
          patientName: 'Марія',
          createdAt: DateTime(2026, 5, 4),
        ),
      );

      await _pump(
        tester,
        repository: patientDevice,
        role: UserRole.patient,
        inviteService: invites,
      );
      await tester.pumpAndSettle();

      // Код, створений до появи хмари, автоматично опубліковано.
      expect((await invites.find(code))?.patientName, 'Марія');

      // Отже, його можна ввести на іншому пристрої.
      final caregiverDevice = MemoryHealthRepository();
      await _pump(
        tester,
        repository: caregiverDevice,
        role: UserRole.caregiver,
        inviteService: invites,
      );
      await tester.enterText(find.byType(TextField).at(0), code);
      await tester.enterText(find.byType(TextField).at(1), 'Олена');
      await tester.tap(find.text('Підключитися'));
      await tester.pumpAndSettle();

      final linked = await caregiverDevice.loadFamilyLink();
      expect(linked?.isLinked, isTrue);
      expect(linked?.patientName, 'Марія');
    });
  });

  group('FamilyScreen (без мережі)', () {
    testWidgets(
      'створює код локально, навіть якщо спільне сховище недоступне',
      (tester) async {
        final repository = MemoryHealthRepository();
        await _pump(
          tester,
          repository: repository,
          role: UserRole.patient,
          inviteService: _OfflineInviteService(),
        );

        await tester.enterText(find.byType(TextField).first, 'Марія');
        await tester.tap(find.text('Створити код запрошення'));
        await tester.pumpAndSettle();

        final link = await repository.loadFamilyLink();
        expect(link, isNotNull);
        expect(link!.patientName, 'Марія');
        expect(find.text(link.code), findsOneWidget);
        expect(find.text('Код ще не використано'), findsOneWidget);
      },
    );

    testWidgets('демонстраційний код працює без спільного сховища', (
      tester,
    ) async {
      final repository = MemoryHealthRepository();
      await _pump(
        tester,
        repository: repository,
        role: UserRole.caregiver,
        inviteService: _OfflineInviteService(),
      );

      await tester.enterText(find.byType(TextField).at(0), '123456');
      await tester.enterText(find.byType(TextField).at(1), 'Олена');
      await tester.tap(find.text('Підключитися'));
      await tester.pumpAndSettle();

      final link = await repository.loadFamilyLink();
      expect(link?.isLinked, isTrue);
      expect(link?.patientName, 'Марія Іванівна');
    });
  });
}
