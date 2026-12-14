import '../domain/family_link.dart';

/// Обмін кодами запрошення між пристроями.
///
/// Локальне сховище ([HealthRepository]) зберігає зв’язок на конкретному
/// пристрої. Щоб код, створений на телефоні пацієнта, спрацював на
/// телефоні родича, він публікується в спільному сховищі (Firestore).
abstract class FamilyInviteService {
  /// Публікує або оновлює код запрошення у спільному сховищі.
  Future<void> publish(FamilyLink link);

  /// Знаходить запрошення за шестизначним кодом.
  Future<FamilyLink?> find(String code);

  /// Позначає запрошення як підключене до родича.
  Future<FamilyLink?> linkCaregiver(String code, String caregiverName);

  /// Знімає підключення родича зі спільного запрошення.
  Future<void> unlink(String code);

  /// Видаляє код (наприклад, коли пацієнт створює новий).
  Future<void> unpublish(String code);
}

/// Сховище в пам’яті для тестів і демо-режиму без Firebase.
///
/// Працює в межах одного запуску застосунку, тому не потребує мережі.
class MemoryFamilyInviteService implements FamilyInviteService {
  final Map<String, FamilyLink> _links = {};

  @override
  Future<void> publish(FamilyLink link) async {
    _links[link.code] = link;
  }

  @override
  Future<FamilyLink?> find(String code) async => _links[code.trim()];

  @override
  Future<FamilyLink?> linkCaregiver(String code, String caregiverName) async {
    final link = _links[code.trim()];
    if (link == null) return null;
    final linked = link.withCaregiver(caregiverName);
    _links[linked.code] = linked;
    return linked;
  }

  @override
  Future<void> unlink(String code) async {
    final key = code.trim();
    final link = _links[key];
    if (link == null) return;
    _links[key] = link.withoutCaregiver();
  }

  @override
  Future<void> unpublish(String code) async {
    _links.remove(code.trim());
  }
}
