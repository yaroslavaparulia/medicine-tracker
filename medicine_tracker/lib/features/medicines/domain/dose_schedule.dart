import '../../../core/date_format.dart';
import 'intake_record.dart';
import 'medication.dart';

/// Статус прийому на конкретний день, обчислений з розкладу.
enum DoseStatus {
  pending('Заплановано'),
  due('Час прийняти'),
  taken('Прийнято'),
  skipped('Пропущено'),
  missed('Пропущено'),
  snoozed('Відкладено');

  const DoseStatus(this.label);

  final String label;

  bool get isActionable =>
      this == DoseStatus.pending ||
      this == DoseStatus.due ||
      this == DoseStatus.missed ||
      this == DoseStatus.snoozed;
}

/// Один запланований прийом препарату.
class DoseOccurrence {
  const DoseOccurrence({
    required this.medication,
    required this.scheduledAt,
    required this.status,
    this.record,
  });

  final Medication medication;
  final DateTime scheduledAt;
  final DoseStatus status;
  final IntakeRecord? record;

  String get date => dateKey(scheduledAt);
  String get time => timeKey(scheduledAt);

  /// Людино-читабельний підпис для списку прийомів.
  String get title => medication.name;
}

/// Обчислення розкладу прийомів без збереження похідних статусів.
///
/// Це чиста логіка: якщо прийом не відмічено, він стає «простроченим»
/// через [missedAfter] після запланованого часу. Саме тому застосунок
/// може показувати актуальний статус навіть без фонових задач.
class DoseSchedule {
  const DoseSchedule._();

  static const Duration missedAfter = Duration(minutes: 60);

  static List<DoseOccurrence> forDay({
    required DateTime day,
    required List<Medication> medications,
    required List<IntakeRecord> intakes,
    required DateTime now,
    bool includePaused = false,
  }) {
    final records = {for (final intake in intakes) intake.key: intake};
    final occurrences = <DoseOccurrence>[];

    for (final medication in medications) {
      if (!medication.isScheduledOn(day, includePaused: includePaused)) {
        continue;
      }
      for (final time in medication.times) {
        final scheduledAt = atTime(day, time);
        final record = records['${medication.id}|${dateKey(day)}|$time'];
        occurrences.add(
          DoseOccurrence(
            medication: medication,
            scheduledAt: scheduledAt,
            status: _statusFor(
              scheduledAt: scheduledAt,
              record: record,
              now: now,
            ),
            record: record,
          ),
        );
      }
    }

    occurrences.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return occurrences;
  }

  static List<DoseOccurrence> forLastDays({
    required DateTime now,
    required int days,
    required List<Medication> medications,
    required List<IntakeRecord> intakes,
  }) {
    final result = <DoseOccurrence>[];
    for (final day in lastDays(now, days)) {
      result.addAll(
        forDay(day: day, medications: medications, intakes: intakes, now: now),
      );
    }
    return result;
  }

  static DoseStatus _statusFor({
    required DateTime scheduledAt,
    required IntakeRecord? record,
    required DateTime now,
  }) {
    if (record != null) {
      switch (record.status) {
        case IntakeStatus.taken:
          return DoseStatus.taken;
        case IntakeStatus.skipped:
          return DoseStatus.skipped;
        case IntakeStatus.snoozed:
          final snoozeUntil = record.snoozeUntil;
          if (snoozeUntil != null && now.isBefore(snoozeUntil)) {
            return DoseStatus.snoozed;
          }
      }
    }

    final elapsed = now.difference(scheduledAt);
    if (elapsed >= missedAfter) return DoseStatus.missed;
    if (elapsed >= Duration.zero) return DoseStatus.due;
    return DoseStatus.pending;
  }
}
