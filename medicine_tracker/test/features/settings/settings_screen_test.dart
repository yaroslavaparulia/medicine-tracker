import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/core/app_settings.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';
import 'package:medicine_tracker/features/settings/presentation/settings_screen.dart';

void main() {
  testWidgets('змінює розмір тексту та контраст', (tester) async {
    final controller = AppSettingsController();
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          controller: controller,
          repository: MemoryHealthRepository(),
        ),
      ),
    );

    await tester.tap(find.text('Великий'));
    await tester.pumpAndSettle();
    expect(controller.fontScale, AppSettingsController.largeFontScale);

    await tester.tap(find.text('Дуже великий'));
    await tester.pumpAndSettle();
    expect(controller.fontScale, AppSettingsController.extraLargeFontScale);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(controller.highContrast, isTrue);
  });

  testWidgets('додає демонстраційні ліки', (tester) async {
    final repository = MemoryHealthRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          controller: AppSettingsController(),
          repository: repository,
        ),
      ),
    );

    await tester.tap(find.text('Додати демонстраційні ліки'));
    await tester.pumpAndSettle();

    expect(find.text('Додано препаратів: 3'), findsOneWidget);
    expect(await repository.loadMedications(), hasLength(3));

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Додати демонстраційні ліки'));
    await tester.pumpAndSettle();

    expect(find.text('Демонстраційні препарати вже додані'), findsOneWidget);
    expect(await repository.loadMedications(), hasLength(3));
  });

  testWidgets('показує діалог про застосунок', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          controller: AppSettingsController(),
          repository: MemoryHealthRepository(),
        ),
      ),
    );

    await tester.tap(find.text('Про застосунок'));
    await tester.pumpAndSettle();

    expect(find.text('Medicine Tracker'), findsOneWidget);
    expect(find.text('1.0.0 (MVP)'), findsOneWidget);
  });
}
