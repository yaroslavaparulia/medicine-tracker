import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/medicines/domain/intake_record.dart';

void main() {
  group('IntakeRecord', () {
    IntakeRecord record({
      IntakeStatus status = IntakeStatus.taken,
      DateTime? snoozeUntil,
    }) {
      return IntakeRecord(
        medicationId: 'm1',
        date: '2026-05-04',
        time: '08:00',
        status: status,
        updatedAt: DateTime(2026, 5, 4, 8, 1),
        snoozeUntil: snoozeUntil,
      );
    }

    test('key складається з препарату, дати й часу', () {
      expect(record().key, 'm1|2026-05-04|08:00');
    });

    test('isSnoozed істинний лише для відкладеного прийому', () {
      expect(record(status: IntakeStatus.snoozed).isSnoozed, isTrue);
      expect(record(status: IntakeStatus.taken).isSnoozed, isFalse);
      expect(record(status: IntakeStatus.skipped).isSnoozed, isFalse);
    });

    test('JSON round-trip зберігає статус і snoozeUntil', () {
      final original = record(
        status: IntakeStatus.snoozed,
        snoozeUntil: DateTime(2026, 5, 4, 8, 10),
      );

      final restored = IntakeRecord.fromJson(original.toJson());

      expect(restored.medicationId, original.medicationId);
      expect(restored.date, original.date);
      expect(restored.time, original.time);
      expect(restored.status, IntakeStatus.snoozed);
      expect(restored.updatedAt, original.updatedAt);
      expect(restored.snoozeUntil, original.snoozeUntil);
    });

    test('fromJson має безпечні значення за замовчуванням', () {
      final restored = IntakeRecord.fromJson(const {});

      expect(restored.medicationId, isEmpty);
      expect(restored.status, IntakeStatus.taken);
      expect(restored.snoozeUntil, isNull);
    });

    test('IntakeStatus.fromName розпізнає назви', () {
      expect(IntakeStatus.fromName('taken'), IntakeStatus.taken);
      expect(IntakeStatus.fromName('skipped'), IntakeStatus.skipped);
      expect(IntakeStatus.fromName('snoozed'), IntakeStatus.snoozed);
      expect(IntakeStatus.fromName('unknown'), isNull);
      expect(IntakeStatus.fromName(null), isNull);
    });
  });
}
