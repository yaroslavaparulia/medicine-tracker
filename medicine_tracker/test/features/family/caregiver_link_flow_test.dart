import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/auth/data/demo_auth_repository.dart';
import 'package:medicine_tracker/features/auth/domain/user_role.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';
import 'package:medicine_tracker/main.dart';

/// Наскрізний сценарій демо-режиму: пацієнт створює код, опікун
/// підключається за ним на тому самому пристрої.
void main() {
  testWidgets('код, створений пацієнтом, підключає опікуна', (tester) async {
    final health = MemoryHealthRepository();
    final auth = DemoAuthRepository(initialRole: UserRole.patient);

    await tester.pumpWidget(
      MedicineTrackerApp(
        repository: auth,
        healthRepository: health,
        initialRole: UserRole.patient,
      ),
    );
    await tester.pumpAndSettle();

    final familyCard = find.text('Родинний доступ');
    await tester.scrollUntilVisible(
      familyCard,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(familyCard);
    await tester.pumpAndSettle();
    expect(find.text('Запросіть родича'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Марія');
    final createButton = find.text('Створити код запрошення');
    await tester.scrollUntilVisible(
      createButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    final code = (await health.loadFamilyLink())!.code;
    expect(code, hasLength(6));

    // pageBack() шукає англійський tooltip «Back», а застосунок
    // локалізовано українською, тому натискаємо BackButton напряму.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Змінити роль (демо)'));
    await tester.pumpAndSettle();
    expect(find.text('Панель опікуна'), findsOneWidget);

    await tester.tap(find.text('Підключитися за кодом'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), code);
    await tester.enterText(find.byType(TextField).at(1), 'Олена');
    final connectButton = find.text('Підключитися');
    await tester.ensureVisible(connectButton);
    await tester.tap(connectButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('Підключено як Олена'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Марія'), findsOneWidget);
    expect(find.text('Підключено як Олена'), findsOneWidget);

    await tester.tap(find.byTooltip('Змінити роль (демо)'));
    await tester.pumpAndSettle();
    final link = await health.loadFamilyLink();
    expect(link?.isLinked, isTrue);
    expect(link?.caregiverName, 'Олена');
    expect(link?.patientName, 'Марія');

    final familyTitle = find.text('Родинний доступ');
    await tester.scrollUntilVisible(
      familyTitle,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Підключено: Олена'), findsOneWidget);
  });
}
