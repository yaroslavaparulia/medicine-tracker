import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/family/domain/family_link.dart';
import 'package:medicine_tracker/features/family/domain/reminder_alert.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';
import 'package:medicine_tracker/features/medicines/domain/intake_record.dart';
import 'package:medicine_tracker/features/medicines/domain/medication.dart';
import 'package:medicine_tracker/features/wellbeing/domain/wellbeing_entry.dart';

Medication _medication(String id, String name) => Medication(
  id: id,
  name: name,
  dosage: '1 таблетка',
  form: MedicationForm.tablet,
  times: const ['08:00'],
);

IntakeRecord _intake(String medicationId, DateTime updatedAt) => IntakeRecord(
  medicationId: medicationId,
  date: '2026-05-04',
  time: '08:00',
  status: IntakeStatus.taken,
  updatedAt: updatedAt,
);

void main() {
  group('MemoryHealthRepository', () {
    test('сортує препарати за назвою', () async {
      final repository = MemoryHealthRepository();
      await repository.saveMedication(_medication('b', 'Бета'));
      await repository.saveMedication(_medication('a', 'Альфа'));

      final medications = await repository.loadMedications();

      expect(medications.map((item) => item.name), ['Альфа', 'Бета']);
    });

    test('видалення препарату прибирає його прийоми', () async {
      final repository = MemoryHealthRepository();
      await repository.saveMedication(_medication('a', 'Альфа'));
      await repository.saveMedication(_medication('b', 'Бета'));
      await repository.saveIntake(_intake('a', DateTime(2026, 5, 4, 9)));
      await repository.saveIntake(_intake('b', DateTime(2026, 5, 4, 10)));

      await repository.deleteMedication('a');

      final intakes = await repository.loadIntakes();
      expect(intakes.map((item) => item.medicationId), ['b']);
      expect(await repository.loadMedications(), hasLength(1));
    });

    test('прийоми сортуються за часом оновлення', () async {
      final repository = MemoryHealthRepository();
      await repository.saveIntake(_intake('b', DateTime(2026, 5, 4, 10)));
      await repository.saveIntake(_intake('a', DateTime(2026, 5, 4, 9)));

      final intakes = await repository.loadIntakes();

      expect(intakes.map((item) => item.medicationId), ['a', 'b']);
    });

    test('самопочуття оновлюється за датою та сортується', () async {
      final repository = MemoryHealthRepository();
      await repository.saveWellbeingEntry(
        const WellbeingEntry(date: '2026-05-03', level: 2),
      );
      await repository.saveWellbeingEntry(
        const WellbeingEntry(date: '2026-05-04', level: 3),
      );
      await repository.saveWellbeingEntry(
        const WellbeingEntry(date: '2026-05-03', level: 5, note: 'краще'),
      );

      final entries = await repository.loadWellbeingEntries();

      expect(entries.map((item) => item.date), ['2026-05-04', '2026-05-03']);
      expect(entries.last.level, 5);
      expect(entries.last.note, 'краще');
    });

    test('родинний зв’язок зберігається та очищується', () async {
      final repository = MemoryHealthRepository();
      expect(await repository.loadFamilyLink(), isNull);

      final link = FamilyLink(
        code: '123456',
        patientName: 'Марія',
        createdAt: DateTime(2026, 5, 4),
      );
      await repository.saveFamilyLink(link);
      expect((await repository.loadFamilyLink())?.code, '123456');

      await repository.saveFamilyLink(null);
      expect(await repository.loadFamilyLink(), isNull);
    });

    test('нагадування зберігаються, сортуються та видаляються', () async {
      final repository = MemoryHealthRepository();
      await repository.saveReminderAlert(
        ReminderAlert(
          id: 'older',
          fromName: 'Олена',
          message: 'Перше',
          createdAt: DateTime(2026, 5, 4, 9),
        ),
      );
      await repository.saveReminderAlert(
        ReminderAlert(
          id: 'newer',
          fromName: 'Олена',
          message: 'Друге',
          createdAt: DateTime(2026, 5, 4, 10),
        ),
      );

      final alerts = await repository.loadReminderAlerts();
      expect(alerts.map((item) => item.id), ['newer', 'older']);

      await repository.deleteReminderAlert('newer');
      expect((await repository.loadReminderAlerts()).single.id, 'older');
    });

    test('кожна зміна викликає onChanged', () async {
      final repository = _TrackingRepository();

      await repository.saveMedication(_medication('a', 'Альфа'));
      await repository.saveIntake(_intake('a', DateTime(2026, 5, 4, 9)));
      await repository.saveWellbeingEntry(
        const WellbeingEntry(date: '2026-05-04', level: 4),
      );
      await repository.saveFamilyLink(null);
      await repository.deleteMedication('a');

      expect(repository.changes, 5);
    });
  });
}

class _TrackingRepository extends MemoryHealthRepository {
  int changes = 0;

  @override
  Future<void> onChanged() async {
    changes++;
  }
}
