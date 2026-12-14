import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/core/date_format.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';
import 'package:medicine_tracker/features/history/presentation/history_screen.dart';
import 'package:medicine_tracker/features/medicines/domain/intake_record.dart';
import 'package:medicine_tracker/features/medicines/domain/medication.dart';
import 'package:medicine_tracker/features/wellbeing/domain/wellbeing_entry.dart';

void main() {
  Future<MemoryHealthRepository> pumpHistory(
    WidgetTester tester, {
    MemoryHealthRepository? repository,
  }) async {
    final health = repository ?? MemoryHealthRepository();
    await tester.pumpWidget(
      MaterialApp(home: HistoryScreen(repository: health)),
    );
    await tester.pumpAndSettle();
    return health;
  }

  testWidgets('порожня історія показує сім днів без записів', (tester) async {
    await pumpHistory(tester);

    expect(find.text('Останні 7 днів'), findsOneWidget);
    expect(find.text('Немає записів'), findsWidgets);
  });

  testWidgets('показує прийоми та самопочуття за сьогодні', (tester) async {
    final repository = MemoryHealthRepository();
    await repository.saveMedication(
      const Medication(
        id: 'm1',
        name: 'Метформін',
        dosage: '500 мг',
        form: MedicationForm.tablet,
        times: ['08:00'],
      ),
    );
    await repository.saveIntake(
      IntakeRecord(
        medicationId: 'm1',
        date: dateKey(DateTime.now()),
        time: '08:00',
        status: IntakeStatus.taken,
        updatedAt: DateTime.now(),
      ),
    );
    await repository.saveWellbeingEntry(
      WellbeingEntry(date: dateKey(DateTime.now()), level: 4, note: 'добре'),
    );

    await pumpHistory(tester, repository: repository);

    expect(find.textContaining('Метформін · 500 мг'), findsWidgets);
    expect(find.text('Прийнято'), findsOneWidget);
    expect(find.textContaining('Самопочуття: Добре'), findsOneWidget);
  });

  testWidgets('зберігає в історії прийоми призупиненого препарату', (
    tester,
  ) async {
    final repository = MemoryHealthRepository();
    await repository.saveMedication(
      Medication(
        id: 'paused',
        name: 'Магній',
        dosage: '1 таблетка',
        form: MedicationForm.tablet,
        times: const ['09:00'],
        isPaused: true,
      ),
    );
    await repository.saveIntake(
      IntakeRecord(
        medicationId: 'paused',
        date: dateKey(DateTime.now()),
        time: '09:00',
        status: IntakeStatus.taken,
        updatedAt: DateTime.now(),
      ),
    );

    await pumpHistory(tester, repository: repository);

    expect(find.textContaining('Магній · 1 таблетка'), findsWidgets);
    expect(find.text('Прийнято'), findsOneWidget);
  });
}
