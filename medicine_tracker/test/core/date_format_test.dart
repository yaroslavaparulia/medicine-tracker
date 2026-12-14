import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/core/date_format.dart';

void main() {
  group('date_format', () {
    test('twoDigits додає провідний нуль', () {
      expect(twoDigits(0), '00');
      expect(twoDigits(5), '05');
      expect(twoDigits(12), '12');
    });

    test('dateKey і timeKey формують стабільні ключі', () {
      final date = DateTime(2026, 5, 4, 7, 9);
      expect(dateKey(date), '2026-05-04');
      expect(timeKey(date), '07:09');
    });

    test('formatDate показує дату у звичному форматі', () {
      expect(formatDate(DateTime(2026, 12, 31)), '31.12.2026');
    });

    test('formatDateFromKey перетворює ключ або повертає його без змін', () {
      expect(formatDateFromKey('2026-05-04'), '04.05.2026');
      expect(formatDateFromKey('invalid'), 'invalid');
    });

    test('weekdayName і weekdayFullName знають українські назви', () {
      expect(weekdayName(1), 'Пн');
      expect(weekdayName(7), 'Нд');
      expect(weekdayFullName(3), 'середа');
      expect(weekdayName(0), '');
      expect(weekdayFullName(8), '');
    });

    test('atTime поєднує дату й час', () {
      final result = atTime(DateTime(2026, 5, 4), '08:30');
      expect(result, DateTime(2026, 5, 4, 8, 30));
      expect(atTime(DateTime(2026, 5, 4), 'bad'), DateTime(2026, 5, 4));
    });

    test('lastDays повертає дні від найновішого до найстарішого', () {
      final days = lastDays(DateTime(2026, 5, 4, 15), 3);
      expect(days, [
        DateTime(2026, 5, 4),
        DateTime(2026, 5, 3),
        DateTime(2026, 5, 2),
      ]);
    });
  });
}
