import '../../family/domain/family_link.dart';
import '../../medicines/domain/medication.dart';
import 'health_repository.dart';

/// Демонстраційні дані для швидкого показу застосунку.
///
/// Використовуються в демо-режимі та за кнопкою «Додати приклад»,
/// щоб не вводити препарати вручну під час захисту роботи.
class DemoData {
  const DemoData._();

  static List<Medication> medications() {
    return [
      Medication(
        id: 'demo-metformin',
        name: 'Метформін',
        dosage: '500 мг',
        form: MedicationForm.tablet,
        note: 'Після сніданку',
        times: const ['08:00'],
      ),
      Medication(
        id: 'demo-vitamin-d',
        name: 'Вітамін D',
        dosage: '1000 МО',
        form: MedicationForm.drops,
        note: 'Під час обіду',
        times: const ['13:00'],
      ),
      Medication(
        id: 'demo-aspirin',
        name: 'Аспірин',
        dosage: '100 мг',
        form: MedicationForm.tablet,
        note: 'Після вечері',
        times: const ['20:00'],
      ),
    ];
  }

  /// Додає демонстраційні препарати, якщо список порожній.
  ///
  /// Повертає кількість доданих записів, щоб екран міг показати
  /// інформативне повідомлення.
  static Future<int> seed(
    HealthRepository repository, {
    bool withFamilyLink = false,
  }) async {
    final existing = await repository.loadMedications();
    var added = 0;
    if (existing.isEmpty) {
      for (final medication in medications()) {
        await repository.saveMedication(medication);
        added++;
      }
    }

    if (withFamilyLink && await repository.loadFamilyLink() == null) {
      await repository.saveFamilyLink(
        FamilyLink(
          code: '123456',
          patientName: 'Марія Іванівна',
          createdAt: DateTime.now(),
        ),
      );
    }

    return added;
  }
}
