import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/family/domain/family_link.dart';

void main() {
  group('FamilyLink', () {
    final link = FamilyLink(
      code: '123456',
      patientName: 'Марія Іванівна',
      createdAt: DateTime(2026, 5, 4, 9),
    );

    test('новостворений код ще не підключений', () {
      expect(link.isLinked, isFalse);
      expect(link.caregiverName, isNull);
    });

    test('withCaregiver підключає родича', () {
      final linked = link.withCaregiver('Олена');

      expect(linked.isLinked, isTrue);
      expect(linked.caregiverName, 'Олена');
      expect(linked.code, link.code);
      expect(linked.patientName, link.patientName);
    });

    test('порожнє ім’я не вважається підключенням', () {
      expect(link.withCaregiver('   ').isLinked, isFalse);
    });

    test('withoutCaregiver знімає підключення', () {
      final unlinked = link.withCaregiver('Олена').withoutCaregiver();

      expect(unlinked.isLinked, isFalse);
      expect(unlinked.code, link.code);
    });

    test('matchesCode ігнорує пробіли навколо', () {
      expect(link.matchesCode(' 123456 '), isTrue);
      expect(link.matchesCode('654321'), isFalse);
    });

    test('JSON round-trip зберігає поля', () {
      final original = link.withCaregiver('Олена');

      final restored = FamilyLink.fromJson(original.toJson());

      expect(restored.code, original.code);
      expect(restored.patientName, original.patientName);
      expect(restored.createdAt, original.createdAt);
      expect(restored.caregiverName, 'Олена');
    });

    test('fromJson має безпечні значення за замовчуванням', () {
      final restored = FamilyLink.fromJson(const {});

      expect(restored.code, isEmpty);
      expect(restored.patientName, 'Пацієнт');
      expect(restored.caregiverName, isNull);
    });
  });
}
