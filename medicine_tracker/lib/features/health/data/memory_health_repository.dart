import 'package:flutter/foundation.dart';

import '../../family/domain/family_link.dart';
import '../../family/domain/reminder_alert.dart';
import '../../medicines/domain/intake_record.dart';
import '../../medicines/domain/medication.dart';
import '../../wellbeing/domain/wellbeing_entry.dart';
import 'health_repository.dart';

/// Сховище в пам’яті для демонстрацій і тестів.
///
/// [LocalHealthRepository] успадковує його та додає збереження у
/// `SharedPreferences`, тому вся логіка роботи з колекціями описана один раз.
class MemoryHealthRepository implements HealthRepository {
  @protected
  final Map<String, Medication> medicationsById = {};

  @protected
  final Map<String, IntakeRecord> intakesByKey = {};

  @protected
  final Map<String, WellbeingEntry> wellbeingByDate = {};

  @protected
  FamilyLink? familyLink;

  @protected
  final Map<String, ReminderAlert> alertsById = {};

  /// Викликається після кожної зміни. Локальна реалізація перевизначає
  /// його, щоб записати стан на диск.
  @protected
  Future<void> onChanged() async {}

  @override
  Future<List<Medication>> loadMedications() async {
    final medications = medicationsById.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return medications;
  }

  @override
  Future<void> saveMedication(Medication medication) async {
    medicationsById[medication.id] = medication;
    await onChanged();
  }

  @override
  Future<void> deleteMedication(String id) async {
    medicationsById.remove(id);
    intakesByKey.removeWhere((key, _) => key.startsWith('$id|'));
    await onChanged();
  }

  @override
  Future<List<IntakeRecord>> loadIntakes() async {
    return intakesByKey.values.toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
  }

  @override
  Future<void> saveIntake(IntakeRecord record) async {
    intakesByKey[record.key] = record;
    await onChanged();
  }

  @override
  Future<List<WellbeingEntry>> loadWellbeingEntries() async {
    return wellbeingByDate.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> saveWellbeingEntry(WellbeingEntry entry) async {
    wellbeingByDate[entry.date] = entry;
    await onChanged();
  }

  @override
  Future<FamilyLink?> loadFamilyLink() async => familyLink;

  @override
  Future<void> saveFamilyLink(FamilyLink? link) async {
    familyLink = link;
    await onChanged();
  }

  @override
  Future<List<ReminderAlert>> loadReminderAlerts() async {
    return alertsById.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> saveReminderAlert(ReminderAlert alert) async {
    alertsById[alert.id] = alert;
    await onChanged();
  }

  @override
  Future<void> deleteReminderAlert(String id) async {
    alertsById.remove(id);
    await onChanged();
  }
}
