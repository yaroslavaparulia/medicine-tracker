import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/medicines/domain/medication.dart';

void main() {
  group('Medication', () {
    test('isScheduledOn враховує день тижня, час і паузу', () {
      final medication = Medication(
        id: 'm1',
        name: 'Метформін',
        dosage: '500 мг',
        form: MedicationForm.tablet,
        times: const ['08:00'],
        weekdays: const {1, 3, 5},
      );

      expect(medication.isScheduledOn(DateTime(2026, 5, 4)), isTrue);
      expect(medication.isScheduledOn(DateTime(2026, 5, 5)), isFalse);
      expect(
        medication.copyWith(isPaused: true).isScheduledOn(DateTime(2026, 5, 4)),
        isFalse,
      );
      expect(
        medication
            .copyWith(times: const [])
            .isScheduledOn(DateTime(2026, 5, 4)),
        isFalse,
      );
      expect(
        medication
            .copyWith(isPaused: true)
            .isScheduledOn(DateTime(2026, 5, 4), includePaused: true),
        isTrue,
      );
    });

    test('weekdaysLabel повертає зрозумілий підпис', () {
      final daily = Medication(
        id: 'm1',
        name: 'A',
        dosage: '1',
        form: MedicationForm.tablet,
      );
      expect(daily.weekdaysLabel, 'Щодня');
      expect(
        daily.copyWith(weekdays: const {1, 2, 3, 4, 5}).weekdaysLabel,
        'Пн–Пт',
      );
      expect(daily.copyWith(weekdays: const {6, 7}).weekdaysLabel, 'Вихідні');
      expect(
        daily.copyWith(weekdays: const {1, 3, 5}).weekdaysLabel,
        'Пн, Ср, Пт',
      );
    });

    test('JSON round-trip зберігає всі поля', () {
      final original = Medication(
        id: 'm1',
        name: 'Аспірин',
        dosage: '100 мг',
        form: MedicationForm.capsule,
        note: 'Після їжі',
        times: const ['08:00', '20:00'],
        weekdays: const {1, 2, 3, 4, 5},
        isPaused: true,
      );

      final restored = Medication.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.dosage, original.dosage);
      expect(restored.form, original.form);
      expect(restored.note, original.note);
      expect(restored.times, original.times);
      expect(restored.weekdays, original.weekdays);
      expect(restored.isPaused, isTrue);
    });

    test('fromJson використовує безпечні значення за замовчуванням', () {
      final medication = Medication.fromJson(const {});

      expect(medication.id, isNotEmpty);
      expect(medication.name, isEmpty);
      expect(medication.form, MedicationForm.other);
      expect(medication.weekdays, {1, 2, 3, 4, 5, 6, 7});
      expect(medication.isPaused, isFalse);
    });

    test('copyWith змінює лише передані поля', () {
      final original = Medication(
        id: 'm1',
        name: 'A',
        dosage: '1',
        form: MedicationForm.tablet,
        times: const ['08:00'],
      );

      final changed = original.copyWith(name: 'B', isPaused: true);

      expect(changed.id, original.id);
      expect(changed.name, 'B');
      expect(changed.dosage, original.dosage);
      expect(changed.isPaused, isTrue);
      expect(changed.times, original.times);
    });
  });

  group('MedicationForm.fromName', () {
    test('повертає форму за назвою або other', () {
      expect(MedicationForm.fromName('tablet'), MedicationForm.tablet);
      expect(MedicationForm.fromName('capsule'), MedicationForm.capsule);
      expect(MedicationForm.fromName('unknown'), MedicationForm.other);
      expect(MedicationForm.fromName(null), MedicationForm.other);
    });
  });
}
