import '../../family/domain/family_link.dart';
import '../../family/domain/reminder_alert.dart';
import '../../medicines/domain/intake_record.dart';
import '../../medicines/domain/medication.dart';
import '../../wellbeing/domain/wellbeing_entry.dart';

/// Контракт локального сховища даних про здоров’я.
///
/// Свідомо не залежить від Firebase: застосунок має працювати офлайн,
/// а тести — без мережі. Хмарну синхронізацію можна додати окремою
/// реалізацією цього інтерфейсу.
abstract class HealthRepository {
  Future<List<Medication>> loadMedications();
  Future<void> saveMedication(Medication medication);
  Future<void> deleteMedication(String id);

  Future<List<IntakeRecord>> loadIntakes();
  Future<void> saveIntake(IntakeRecord record);

  Future<List<WellbeingEntry>> loadWellbeingEntries();
  Future<void> saveWellbeingEntry(WellbeingEntry entry);

  Future<FamilyLink?> loadFamilyLink();
  Future<void> saveFamilyLink(FamilyLink? link);

  /// Нагадування від родича, які ще не прочитані пацієнтом.
  Future<List<ReminderAlert>> loadReminderAlerts();
  Future<void> saveReminderAlert(ReminderAlert alert);
  Future<void> deleteReminderAlert(String id);
}
