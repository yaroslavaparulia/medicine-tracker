import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/family/data/family_invite_service.dart';
import 'package:medicine_tracker/features/family/domain/family_link.dart';

FamilyLink _link({String code = '123456', String? caregiverName}) {
  return FamilyLink(
    code: code,
    patientName: 'Марія Іванівна',
    createdAt: DateTime(2026, 5, 4),
    caregiverName: caregiverName,
  );
}

void main() {
  group('MemoryFamilyInviteService', () {
    test('публікує та знаходить код', () async {
      final service = MemoryFamilyInviteService();
      await service.publish(_link());

      final found = await service.find('123456');
      expect(found?.patientName, 'Марія Іванівна');
      expect(found?.isLinked, isFalse);
    });

    test('невідомий код повертає null', () async {
      final service = MemoryFamilyInviteService();
      expect(await service.find('000000'), isNull);
    });

    test('обрізає пробіли навколо коду', () async {
      final service = MemoryFamilyInviteService();
      await service.publish(_link());
      expect(await service.find('  123456  '), isNotNull);
    });

    test('позначає підключення родича', () async {
      final service = MemoryFamilyInviteService();
      await service.publish(_link());

      final linked = await service.linkCaregiver('123456', 'Олена');
      expect(linked?.caregiverName, 'Олена');
      expect(linked?.isLinked, isTrue);
      expect((await service.find('123456'))?.caregiverName, 'Олена');
    });

    test('підключення невідомого коду повертає null', () async {
      final service = MemoryFamilyInviteService();
      expect(await service.linkCaregiver('000000', 'Олена'), isNull);
    });

    test('знімає підключення, зберігаючи пацієнта', () async {
      final service = MemoryFamilyInviteService();
      await service.publish(_link(caregiverName: 'Олена'));

      await service.unlink('123456');

      final found = await service.find('123456');
      expect(found?.caregiverName, isNull);
      expect(found?.patientName, 'Марія Іванівна');
    });

    test('видаляє код', () async {
      final service = MemoryFamilyInviteService();
      await service.publish(_link());

      await service.unpublish('123456');

      expect(await service.find('123456'), isNull);
    });
  });
}
