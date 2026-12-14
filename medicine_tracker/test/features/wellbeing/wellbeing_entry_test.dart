import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/wellbeing/domain/wellbeing_entry.dart';

void main() {
  group('WellbeingEntry', () {
    test('повертає підпис та емодзі для кожного рівня', () {
      expect(WellbeingEntry.labelFor(1), 'Погано');
      expect(WellbeingEntry.labelFor(5), 'Відмінно');
      expect(WellbeingEntry.emojiFor(3), '😐');
      expect(WellbeingEntry.labelFor(0), 'Невідомо');
      expect(WellbeingEntry.emojiFor(6), '');
    });

    test('getters використовують рівень запису', () {
      const entry = WellbeingEntry(date: '2026-05-04', level: 4);

      expect(entry.label, 'Добре');
      expect(entry.emojiForLevel, '🙂');
    });

    test('isValidLevel перевіряє межі шкали', () {
      expect(WellbeingEntry.isValidLevel(1), isTrue);
      expect(WellbeingEntry.isValidLevel(5), isTrue);
      expect(WellbeingEntry.isValidLevel(0), isFalse);
      expect(WellbeingEntry.isValidLevel(6), isFalse);
    });

    test('JSON round-trip зберігає поля', () {
      const original = WellbeingEntry(
        date: '2026-05-04',
        level: 2,
        note: 'важко',
      );

      final restored = WellbeingEntry.fromJson(original.toJson());

      expect(restored.date, original.date);
      expect(restored.level, original.level);
      expect(restored.note, original.note);
    });

    test('fromJson має безпечні значення за замовчуванням', () {
      final entry = WellbeingEntry.fromJson(const {});

      expect(entry.date, isEmpty);
      expect(entry.level, 3);
      expect(entry.note, isEmpty);
    });
  });
}
