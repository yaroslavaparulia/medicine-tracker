import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';
import 'package:medicine_tracker/features/medicines/domain/medication.dart';
import 'package:medicine_tracker/features/medicines/presentation/medications_screen.dart';

void main() {
  testWidgets('порожній список пропонує додати препарат', (tester) async {
    final repository = MemoryHealthRepository();
    await tester.pumpWidget(
      MaterialApp(home: MedicationsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ще немає препаратів'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Додати препарат'));
    await tester.pumpAndSettle();

    expect(find.text('Новий препарат'), findsOneWidget);
  });

  testWidgets('показує препарати та перемикає призупинення', (tester) async {
    final repository = MemoryHealthRepository();
    await repository.saveMedication(
      const Medication(
        id: 'm1',
        name: 'Аспірин',
        dosage: '100 мг',
        form: MedicationForm.tablet,
        times: ['20:00'],
      ),
    );
    await repository.saveMedication(
      const Medication(
        id: 'm2',
        name: 'Метформін',
        dosage: '500 мг',
        form: MedicationForm.tablet,
        times: ['08:00'],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: MedicationsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Аспірин'), findsOneWidget);
    expect(find.text('Метформін'), findsOneWidget);
    expect(find.textContaining('500 мг · 08:00 · Щодня'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    final medications = await repository.loadMedications();
    expect(medications.first.name, 'Аспірин');
    expect(medications.first.isPaused, isTrue);
  });

  testWidgets('відкриває форму редагування при натисканні', (tester) async {
    final repository = MemoryHealthRepository();
    await repository.saveMedication(
      const Medication(
        id: 'm1',
        name: 'Аспірин',
        dosage: '100 мг',
        form: MedicationForm.tablet,
        times: ['20:00'],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: MedicationsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Аспірин'));
    await tester.pumpAndSettle();

    expect(find.text('Редагувати препарат'), findsOneWidget);
  });

  testWidgets('кнопка «Додати» відкриває порожню форму', (tester) async {
    final repository = MemoryHealthRepository();
    await tester.pumpWidget(
      MaterialApp(home: MedicationsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Додати'));
    await tester.pumpAndSettle();

    expect(find.text('Новий препарат'), findsOneWidget);
  });
}
