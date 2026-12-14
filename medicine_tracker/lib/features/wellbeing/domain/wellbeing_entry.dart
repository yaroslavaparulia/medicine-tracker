/// Запис самопочуття за день.
class WellbeingEntry {
  const WellbeingEntry({
    required this.date,
    required this.level,
    this.note = '',
  });

  final String date;
  final int level;
  final String note;

  static const List<String> labels = [
    'Погано',
    'Слабко',
    'Задовільно',
    'Добре',
    'Відмінно',
  ];

  static const List<String> emoji = ['😣', '🙁', '😐', '🙂', '😀'];

  String get label => labelFor(level);
  String get emojiForLevel => emojiFor(level);

  static String labelFor(int level) {
    if (level < 1 || level > labels.length) return 'Невідомо';
    return labels[level - 1];
  }

  static String emojiFor(int level) {
    if (level < 1 || level > emoji.length) return '';
    return emoji[level - 1];
  }

  static bool isValidLevel(int level) => level >= 1 && level <= labels.length;

  Map<String, dynamic> toJson() => {'date': date, 'level': level, 'note': note};

  factory WellbeingEntry.fromJson(Map<String, dynamic> json) {
    return WellbeingEntry(
      date: json['date'] as String? ?? '',
      level: (json['level'] as num?)?.toInt() ?? 3,
      note: json['note'] as String? ?? '',
    );
  }
}
