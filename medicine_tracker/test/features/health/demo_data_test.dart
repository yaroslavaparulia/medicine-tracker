import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/health/data/demo_data.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';

void main() {
  group('DemoData', () {
    test('містить три демонстраційні препарати з часом прийому', () {
      final medications = DemoData.medications();

      expect(medications, hasLength(3));
      expect(medications.every((item) => item.times.isNotEmpty), isTrue);
      expect(
        medications.map((item) => item.name),
        containsAll(['Метформін', 'Вітамін D', 'Аспірин']),
      );
    });

    test('seed додає препарати лише в порожнє сховище', () async {
      final repository = MemoryHealthRepository();

      expect(await DemoData.seed(repository), 3);
      expect(await repository.loadMedications(), hasLength(3));
      expect(await DemoData.seed(repository), 0);
      expect(await repository.loadMedications(), hasLength(3));
    });

    test('seed з withFamilyLink створює родинний зв’язок', () async {
      final repository = MemoryHealthRepository();

      await DemoData.seed(repository, withFamilyLink: true);

      final link = await repository.loadFamilyLink();
      expect(link, isNotNull);
      expect(link!.code, '123456');
      expect(link.patientName, 'Марія Іванівна');
    });

    test('seed не перезаписує наявний родинний зв’язок', () async {
      final repository = MemoryHealthRepository();
      await DemoData.seed(repository, withFamilyLink: true);
      final firstLink = await repository.loadFamilyLink();

      await DemoData.seed(repository, withFamilyLink: true);

      expect(
        (await repository.loadFamilyLink())?.createdAt,
        firstLink?.createdAt,
      );
    });
  });
}
