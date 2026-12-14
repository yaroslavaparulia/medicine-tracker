import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/family/domain/family_link.dart';
import 'package:medicine_tracker/features/family/domain/reminder_alert.dart';
import 'package:medicine_tracker/features/health/data/local_health_repository.dart';
import 'package:medicine_tracker/features/medicines/domain/intake_record.dart';
import 'package:medicine_tracker/features/medicines/domain/medication.dart';
import 'package:medicine_tracker/features/wellbeing/domain/wellbeing_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalHealthRepository', () {
    test('зберігає та відновлює всі дані після перезапуску', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = await LocalHealthRepository.create(
        preferences: preferences,
      );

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
          date: '2026-05-04',
          time: '08:00',
          status: IntakeStatus.taken,
          updatedAt: DateTime(2026, 5, 4, 8, 1),
        ),
      );
      await repository.saveWellbeingEntry(
        const WellbeingEntry(date: '2026-05-04', level: 4, note: 'добре'),
      );
      await repository.saveFamilyLink(
        FamilyLink(
          code: '123456',
          patientName: 'Марія',
          createdAt: DateTime(2026, 5, 4),
          caregiverName: 'Олена',
        ),
      );
      await repository.saveReminderAlert(
        ReminderAlert(
          id: 'alert-1',
          fromName: 'Олена',
          message: 'Не забудьте прийняти ліки',
          createdAt: DateTime(2026, 5, 4, 10),
        ),
      );

      final restored = await LocalHealthRepository.create(
        preferences: preferences,
      );

      expect((await restored.loadMedications()).single.name, 'Метформін');
      expect((await restored.loadIntakes()).single.status, IntakeStatus.taken);
      expect((await restored.loadWellbeingEntries()).single.note, 'добре');
      final link = await restored.loadFamilyLink();
      expect(link?.isLinked, isTrue);
      expect(link?.caregiverName, 'Олена');
      final alerts = await restored.loadReminderAlerts();
      expect(alerts.single.fromName, 'Олена');
      expect(alerts.single.message, 'Не забудьте прийняти ліки');
    });

    test('прочитане нагадування видаляється з диска', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = await LocalHealthRepository.create(
        preferences: preferences,
      );
      await repository.saveReminderAlert(
        ReminderAlert(
          id: 'alert-1',
          fromName: 'Олена',
          message: 'Нагадування',
          createdAt: DateTime(2026, 5, 4, 10),
        ),
      );

      await repository.deleteReminderAlert('alert-1');

      final restored = await LocalHealthRepository.create(
        preferences: preferences,
      );
      expect(await restored.loadReminderAlerts(), isEmpty);
    });

    test('видалення препарату зберігається на диску', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = await LocalHealthRepository.create(
        preferences: preferences,
      );
      await repository.saveMedication(
        const Medication(
          id: 'm1',
          name: 'Аспірин',
          dosage: '100 мг',
          form: MedicationForm.tablet,
          times: ['20:00'],
        ),
      );

      await repository.deleteMedication('m1');

      final restored = await LocalHealthRepository.create(
        preferences: preferences,
      );
      expect(await restored.loadMedications(), isEmpty);
      expect(preferences.getString('health.medications'), '[]');
    });

    test('зняття родинного зв’язку видаляє ключ', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = await LocalHealthRepository.create(
        preferences: preferences,
      );
      await repository.saveFamilyLink(
        FamilyLink(
          code: '123456',
          patientName: 'Марія',
          createdAt: DateTime(2026, 5, 4),
        ),
      );
      expect(preferences.containsKey('health.familyLink'), isTrue);

      await repository.saveFamilyLink(null);

      expect(preferences.containsKey('health.familyLink'), isFalse);
    });

    test('не падає на неочікуваному форматі збережених даних', () async {
      SharedPreferences.setMockInitialValues({
        'health.medications': '"not-a-list"',
        'health.intakes': 'null',
        'health.wellbeing': '[]',
      });
      final preferences = await SharedPreferences.getInstance();

      final repository = await LocalHealthRepository.create(
        preferences: preferences,
      );

      expect(await repository.loadMedications(), isEmpty);
      expect(await repository.loadIntakes(), isEmpty);
    });

    test('ігнорує пошкоджений JSON замість падіння', () async {
      SharedPreferences.setMockInitialValues({
        'health.medications': '{bad json',
        'health.familyLink': 'not-json',
      });
      final preferences = await SharedPreferences.getInstance();

      final repository = await LocalHealthRepository.create(
        preferences: preferences,
      );

      expect(await repository.loadMedications(), isEmpty);
      expect(await repository.loadFamilyLink(), isNull);
    });

    test(
      'create без явних preferences використовує SharedPreferences',
      () async {
        SharedPreferences.setMockInitialValues({});

        final repository = await LocalHealthRepository.create();

        expect(await repository.loadMedications(), isEmpty);
      },
    );
  });
}
