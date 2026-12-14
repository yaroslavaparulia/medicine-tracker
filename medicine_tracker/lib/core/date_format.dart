/// Форматування дат і часу без зовнішніх залежностей.
///
/// У застосунку дата прийому зберігається як `yyyy-MM-dd`, а час — `HH:mm`.
/// Такий формат зручно порівнювати й серіалізувати в JSON.
String twoDigits(int value) => value.toString().padLeft(2, '0');

String dateKey(DateTime date) =>
    '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';

String timeKey(DateTime date) =>
    '${twoDigits(date.hour)}:${twoDigits(date.minute)}';

String formatDate(DateTime date) =>
    '${twoDigits(date.day)}.${twoDigits(date.month)}.${date.year}';

String formatDateFromKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return key;
  return '${parts[2]}.${parts[1]}.${parts[0]}';
}

String weekdayName(int weekday) {
  const names = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];
  if (weekday < 1 || weekday > names.length) return '';
  return names[weekday - 1];
}

String weekdayFullName(int weekday) {
  const names = [
    'понеділок',
    'вівторок',
    'середа',
    'четвер',
    'п’ятниця',
    'субота',
    'неділя',
  ];
  if (weekday < 1 || weekday > names.length) return '';
  return names[weekday - 1];
}

/// Поєднує дату й час `HH:mm` в один [DateTime].
DateTime atTime(DateTime day, String time) {
  final parts = time.split(':');
  final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
  final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  return DateTime(day.year, day.month, day.day, hour, minute);
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Останні [days] днів у порядку від найновішого до найстарішого.
List<DateTime> lastDays(DateTime now, int days) {
  final today = dateOnly(now);
  return List<DateTime>.generate(
    days,
    (index) => today.subtract(Duration(days: index)),
  );
}
