/// Повідомлення від родича, яке з’являється на головному екрані пацієнта.
///
/// У MVP повідомлення зберігається локально в тому самому сховищі, що й
/// розклад. Це дозволяє повністю відтворити сценарій «опікун нагадав про
/// пропущений прийом» на одному пристрої без сервера.
class ReminderAlert {
  const ReminderAlert({
    required this.id,
    required this.fromName,
    required this.message,
    required this.createdAt,
  });

  final String id;

  /// Ім’я родича, який надіслав нагадування.
  final String fromName;
  final String message;
  final DateTime createdAt;

  static String newId() => 'alert-${DateTime.now().microsecondsSinceEpoch}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'fromName': fromName,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
  };

  factory ReminderAlert.fromJson(Map<String, dynamic> json) {
    return ReminderAlert(
      id: json['id'] as String? ?? newId(),
      fromName: json['fromName'] as String? ?? 'Родич',
      message: json['message'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
