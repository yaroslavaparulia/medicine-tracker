/// Статус, який користувач явно встановив для прийому.
///
/// Статуси «очікує» та «пропущено» не зберігаються: вони обчислюються
/// з розкладу й поточного часу, тому не потребують фонових задач.
enum IntakeStatus {
  taken('Прийнято'),
  skipped('Пропущено'),
  snoozed('Відкладено');

  const IntakeStatus(this.label);

  final String label;

  static IntakeStatus? fromName(String? name) {
    for (final status in IntakeStatus.values) {
      if (status.name == name) return status;
    }
    return null;
  }
}

/// Відмітка про конкретний прийом препарату.
///
/// Ключ прийому — комбінація препарату, дати й запланованого часу.
class IntakeRecord {
  const IntakeRecord({
    required this.medicationId,
    required this.date,
    required this.time,
    required this.status,
    required this.updatedAt,
    this.snoozeUntil,
  });

  final String medicationId;

  /// Дата у форматі `yyyy-MM-dd`.
  final String date;

  /// Запланований час у форматі `HH:mm`.
  final String time;
  final IntakeStatus status;
  final DateTime updatedAt;
  final DateTime? snoozeUntil;

  String get key => '$medicationId|$date|$time';

  bool get isSnoozed => status == IntakeStatus.snoozed;

  Map<String, dynamic> toJson() => {
    'medicationId': medicationId,
    'date': date,
    'time': time,
    'status': status.name,
    'updatedAt': updatedAt.toIso8601String(),
    'snoozeUntil': snoozeUntil?.toIso8601String(),
  };

  factory IntakeRecord.fromJson(Map<String, dynamic> json) {
    return IntakeRecord(
      medicationId: json['medicationId'] as String? ?? '',
      date: json['date'] as String? ?? '',
      time: json['time'] as String? ?? '',
      status:
          IntakeStatus.fromName(json['status'] as String?) ??
          IntakeStatus.taken,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      snoozeUntil: DateTime.tryParse(json['snoozeUntil'] as String? ?? ''),
    );
  }
}
