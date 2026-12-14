import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/history/data/health_report_builder.dart';
import 'package:medicine_tracker/features/medicines/domain/dose_schedule.dart';
import 'package:medicine_tracker/features/medicines/domain/medication.dart';
import 'package:medicine_tracker/features/wellbeing/domain/wellbeing_entry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final medication = Medication(
    id: 'm1',
    name: 'Метформін',
    dosage: '500 мг',
    form: MedicationForm.tablet,
    times: const ['08:00'],
  );

  test('формує PDF з історією прийомів і самопочуття', () async {
    final doses = DoseSchedule.forDay(
      day: DateTime(2026, 5, 4),
      medications: [medication],
      intakes: const [],
      now: DateTime(2026, 5, 4, 12),
    );

    final bytes = await buildHealthReport(
      patientName: 'Марія Іванівна',
      doses: doses,
      wellbeing: const [
        WellbeingEntry(date: '2026-05-04', level: 4, note: 'добре'),
      ],
      generatedAt: DateTime(2026, 5, 4, 12),
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('формує PDF без записів', () async {
    final bytes = await buildHealthReport(
      patientName: 'Пацієнт',
      doses: const [],
      wellbeing: const [],
      generatedAt: DateTime(2026, 5, 4, 12),
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
