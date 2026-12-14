import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/medicines/domain/dose_schedule.dart';
import 'package:medicine_tracker/features/medicines/domain/intake_record.dart';
import 'package:medicine_tracker/features/medicines/domain/medication.dart';

Medication _medication({
  String id = 'm1',
  List<String> times = const ['08:00'],
  Set<int> weekdays = const {1, 2, 3, 4, 5, 6, 7},
  bool isPaused = false,
}) {
  return Medication(
    id: id,
    name: 'Метформін',
    dosage: '500 мг',
    form: MedicationForm.tablet,
    times: times,
    weekdays: weekdays,
    isPaused: isPaused,
  );
}

IntakeRecord _record(
  String status, {
  String time = '08:00',
  DateTime? snoozeUntil,
}) {
  return IntakeRecord(
    medicationId: 'm1',
    date: '2026-05-04',
    time: time,
    status: IntakeStatus.values.firstWhere((item) => item.name == status),
    updatedAt: DateTime(2026, 5, 4, 8),
    snoozeUntil: snoozeUntil,
  );
}

List<DoseOccurrence> _doses({
  required DateTime now,
  List<Medication>? medications,
  List<IntakeRecord> intakes = const [],
  DateTime? day,
}) {
  return DoseSchedule.forDay(
    day: day ?? DateTime(2026, 5, 4),
    medications: medications ?? [_medication()],
    intakes: intakes,
    now: now,
  );
}

void main() {
  group('DoseSchedule', () {
    test('до запланованого часу прийом очікує', () {
      final dose = _doses(now: DateTime(2026, 5, 4, 7, 30)).single;
      expect(dose.status, DoseStatus.pending);
      expect(dose.time, '08:00');
    });

    test('після запланованого часу прийом стає актуальним', () {
      final dose = _doses(now: DateTime(2026, 5, 4, 8, 5)).single;
      expect(dose.status, DoseStatus.due);
    });

    test('через 60 хвилин без відмітки прийом пропущено', () {
      final dose = _doses(now: DateTime(2026, 5, 4, 9, 5)).single;
      expect(dose.status, DoseStatus.missed);
    });

    test('відмітка «Прийнято» перекриває обчислений статус', () {
      final dose = _doses(
        now: DateTime(2026, 5, 4, 12),
        intakes: [_record('taken')],
      ).single;
      expect(dose.status, DoseStatus.taken);
    });

    test('відмітка «Пропущено» зберігається', () {
      final dose = _doses(
        now: DateTime(2026, 5, 4, 12),
        intakes: [_record('skipped')],
      ).single;
      expect(dose.status, DoseStatus.skipped);
    });

    test('відкладений прийом повертається в роботу після snoozeUntil', () {
      final snoozed = _doses(
        now: DateTime(2026, 5, 4, 8, 10),
        intakes: [_record('snoozed', snoozeUntil: DateTime(2026, 5, 4, 8, 20))],
      ).single;
      expect(snoozed.status, DoseStatus.snoozed);

      final dueAgain = _doses(
        now: DateTime(2026, 5, 4, 8, 25),
        intakes: [_record('snoozed', snoozeUntil: DateTime(2026, 5, 4, 8, 20))],
      ).single;
      expect(dueAgain.status, DoseStatus.due);
    });

    test('не враховує препарат в інший день тижня або на паузі', () {
      expect(
        _doses(
          now: DateTime(2026, 5, 4, 8),
          medications: [
            _medication(weekdays: const {2}),
          ],
        ),
        isEmpty,
      );
      expect(
        _doses(
          now: DateTime(2026, 5, 4, 8),
          medications: [_medication(isPaused: true)],
        ),
        isEmpty,
      );
    });

    test('includePaused показує минулі прийоми призупиненого препарату', () {
      final doses = DoseSchedule.forDay(
        day: DateTime(2026, 5, 4),
        medications: [_medication(isPaused: true)],
        intakes: [_record('taken')],
        now: DateTime(2026, 5, 4, 12),
        includePaused: true,
      );

      expect(doses.single.status, DoseStatus.taken);
      expect(doses.single.record, isNotNull);
    });

    test('сортує прийоми за часом', () {
      final doses = _doses(
        now: DateTime(2026, 5, 4, 7),
        medications: [
          _medication(times: const ['20:00', '08:00']),
        ],
      );
      expect(doses.map((dose) => dose.time), ['08:00', '20:00']);
    });

    test('forLastDays повертає прийоми за кожен день', () {
      final doses = DoseSchedule.forLastDays(
        now: DateTime(2026, 5, 4, 12),
        days: 3,
        medications: [_medication()],
        intakes: const [],
      );
      expect(doses.length, 3);
      expect(doses.every((dose) => dose.medication.id == 'm1'), isTrue);
    });
  });
}
