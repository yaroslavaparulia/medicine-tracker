/// Форма випуску препарату.
enum MedicationForm {
  tablet('Таблетка'),
  capsule('Капсула'),
  drops('Краплі'),
  injection('Ін’єкція'),
  other('Інше');

  const MedicationForm(this.label);

  final String label;

  static MedicationForm fromName(String? name) {
    for (final form in MedicationForm.values) {
      if (form.name == name) return form;
    }
    return MedicationForm.other;
  }
}

/// Препарат і його розклад прийому.
///
/// [times] містить час у форматі `HH:mm`, [weekdays] — дні тижня
/// (1 — понеділок, 7 — неділя). Призупинений препарат не потрапляє
/// в розклад, але залишається в списку.
class Medication {
  const Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.form,
    this.note = '',
    this.times = const [],
    this.weekdays = const {1, 2, 3, 4, 5, 6, 7},
    this.isPaused = false,
  });

  final String id;
  final String name;
  final String dosage;
  final MedicationForm form;
  final String note;
  final List<String> times;
  final Set<int> weekdays;
  final bool isPaused;

  static String newId() => 'med-${DateTime.now().microsecondsSinceEpoch}';

  bool isScheduledOn(DateTime day, {bool includePaused = false}) =>
      (includePaused || !isPaused) &&
      weekdays.contains(day.weekday) &&
      times.isNotEmpty;

  String get weekdaysLabel {
    if (weekdays.length == 7) return 'Щодня';
    if (weekdays.length == 5 && weekdays.containsAll(const {1, 2, 3, 4, 5})) {
      return 'Пн–Пт';
    }
    if (weekdays.length == 2 && weekdays.containsAll(const {6, 7})) {
      return 'Вихідні';
    }
    final sorted = weekdays.toList()..sort();
    return sorted.map((day) => _shortWeekday(day)).join(', ');
  }

  static String _shortWeekday(int day) {
    const names = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];
    if (day < 1 || day > names.length) return '';
    return names[day - 1];
  }

  Medication copyWith({
    String? name,
    String? dosage,
    MedicationForm? form,
    String? note,
    List<String>? times,
    Set<int>? weekdays,
    bool? isPaused,
  }) {
    return Medication(
      id: id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      form: form ?? this.form,
      note: note ?? this.note,
      times: times ?? this.times,
      weekdays: weekdays ?? this.weekdays,
      isPaused: isPaused ?? this.isPaused,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'dosage': dosage,
    'form': form.name,
    'note': note,
    'times': times,
    'weekdays': weekdays.toList()..sort(),
    'isPaused': isPaused,
  };

  factory Medication.fromJson(Map<String, dynamic> json) {
    final rawTimes = json['times'];
    final rawWeekdays = json['weekdays'];
    return Medication(
      id: json['id'] as String? ?? newId(),
      name: json['name'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      form: MedicationForm.fromName(json['form'] as String?),
      note: json['note'] as String? ?? '',
      times: rawTimes is List
          ? rawTimes.map((value) => value.toString()).toList()
          : const [],
      weekdays: rawWeekdays is List
          ? rawWeekdays
                .map((value) => int.tryParse(value.toString()))
                .whereType<int>()
                .where((day) => day >= 1 && day <= 7)
                .toSet()
          : const {1, 2, 3, 4, 5, 6, 7},
      isPaused: json['isPaused'] as bool? ?? false,
    );
  }
}
