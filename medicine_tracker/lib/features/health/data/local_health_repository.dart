import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../family/domain/family_link.dart';
import '../../family/domain/reminder_alert.dart';
import '../../medicines/domain/intake_record.dart';
import '../../medicines/domain/medication.dart';
import '../../wellbeing/domain/wellbeing_entry.dart';
import 'memory_health_repository.dart';

/// Локальне сховище на `SharedPreferences`.
///
/// Дані зберігаються як JSON-рядки, тому застосунок працює без мережі
/// та після перезапуску. Це мінімальна реалізація для MVP; синхронізацію
/// з хмарою можна додати пізніше без зміни екранів.
class LocalHealthRepository extends MemoryHealthRepository {
  LocalHealthRepository(this._preferences);

  static const String _medicationsKey = 'health.medications';
  static const String _intakesKey = 'health.intakes';
  static const String _wellbeingKey = 'health.wellbeing';
  static const String _familyKey = 'health.familyLink';
  static const String _alertsKey = 'health.reminderAlerts';

  final SharedPreferences _preferences;

  static Future<LocalHealthRepository> create({
    SharedPreferences? preferences,
  }) async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    final repository = LocalHealthRepository(prefs);
    await repository._restore();
    return repository;
  }

  Future<void> _restore() async {
    _restoreList(_medicationsKey, (json) {
      final medication = Medication.fromJson(json);
      medicationsById[medication.id] = medication;
    });
    _restoreList(_intakesKey, (json) {
      final intake = IntakeRecord.fromJson(json);
      intakesByKey[intake.key] = intake;
    });
    _restoreList(_wellbeingKey, (json) {
      final entry = WellbeingEntry.fromJson(json);
      wellbeingByDate[entry.date] = entry;
    });
    _restoreList(_alertsKey, (json) {
      final alert = ReminderAlert.fromJson(json);
      alertsById[alert.id] = alert;
    });

    final rawFamily = _preferences.getString(_familyKey);
    if (rawFamily != null && rawFamily.isNotEmpty) {
      try {
        familyLink = FamilyLink.fromJson(
          Map<String, dynamic>.from(jsonDecode(rawFamily) as Map),
        );
      } catch (_) {
        // Пошкоджений запис не повинен заважати запуску застосунку.
      }
    }
  }

  void _restoreList(String key, void Function(Map<String, dynamic> json) add) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      for (final item in decoded) {
        if (item is Map) {
          add(Map<String, dynamic>.from(item));
        }
      }
    } catch (_) {
      // Ігноруємо пошкоджений JSON і починаємо з порожнього списку.
    }
  }

  @override
  Future<void> onChanged() async {
    await Future.wait([
      _preferences.setString(
        _medicationsKey,
        jsonEncode(
          medicationsById.values.map((item) => item.toJson()).toList(),
        ),
      ),
      _preferences.setString(
        _intakesKey,
        jsonEncode(intakesByKey.values.map((item) => item.toJson()).toList()),
      ),
      _preferences.setString(
        _wellbeingKey,
        jsonEncode(
          wellbeingByDate.values.map((item) => item.toJson()).toList(),
        ),
      ),
      _preferences.setString(
        _alertsKey,
        jsonEncode(alertsById.values.map((item) => item.toJson()).toList()),
      ),
      _saveFamily(),
    ]);
  }

  Future<bool> _saveFamily() {
    final link = familyLink;
    if (link == null) {
      return _preferences.remove(_familyKey);
    }
    return _preferences.setString(_familyKey, jsonEncode(link.toJson()));
  }
}
