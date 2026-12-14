import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';
import 'package:medicine_tracker/features/medicines/domain/medication.dart';
import 'package:medicine_tracker/features/medicines/presentation/medication_form_screen.dart';

const _medication = Medication(
  id: 'm1',
  name: 'Метформін',
  dosage: '500 мг',
  form: MedicationForm.tablet,
  note: 'Після сніданку',
  times: ['08:00'],
);

void main() {
  Future<void> openForm(
    WidgetTester tester, {
    Medication? medication,
    MemoryHealthRepository? repository,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: _FormHost(
          repository: repository ?? MemoryHealthRepository(),
          medication: medication,
        ),
      ),
    );
    await tester.tap(find.text('Відкрити форму'));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    final save = find.widgetWithText(FilledButton, 'Зберегти');
    await scrollTo(tester, save);
    await tester.tap(save);
    await tester.pumpAndSettle();
  }

  group('MedicationFormScreen', () {
    testWidgets('показує помилки для порожніх обов’язкових полів', (
      tester,
    ) async {
      await openForm(tester);

      await tapSave(tester);

      expect(find.text('Введіть назву препарату'), findsOneWidget);
      expect(find.text('Введіть дозування'), findsOneWidget);
    });

    testWidgets('зберігає новий препарат і повертає результат', (tester) async {
      final repository = MemoryHealthRepository();
      await openForm(tester, repository: repository);

      await tester.enterText(find.byType(TextFormField).at(0), 'Аспірин');
      await tester.enterText(find.byType(TextFormField).at(1), '100 мг');
      await tester.enterText(find.byType(TextFormField).at(2), 'Після вечері');
      await scrollTo(tester, find.text('Призупинити прийом'));
      await tester.tap(find.text('Призупинити прийом'));
      await tapSave(tester);

      final saved = (await repository.loadMedications()).single;
      expect(saved.name, 'Аспірин');
      expect(saved.dosage, '100 мг');
      expect(saved.note, 'Після вечері');
      expect(saved.times, ['08:00']);
      expect(saved.weekdays, {1, 2, 3, 4, 5, 6, 7});
      expect(saved.isPaused, isTrue);
      expect(find.text('result: true'), findsOneWidget);
    });

    testWidgets('дозволяє змінити форму випуску', (tester) async {
      final repository = MemoryHealthRepository();
      await openForm(tester, repository: repository);

      await tester.enterText(find.byType(TextFormField).at(0), 'Аспірин');
      await tester.enterText(find.byType(TextFormField).at(1), '100 мг');
      await tester.tap(find.byType(DropdownButtonFormField<MedicationForm>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Капсула').last);
      await tester.pumpAndSettle();
      await tapSave(tester);

      expect(
        (await repository.loadMedications()).single.form,
        MedicationForm.capsule,
      );
    });

    testWidgets('редагує наявний препарат', (tester) async {
      final repository = MemoryHealthRepository();
      await repository.saveMedication(_medication);
      await openForm(tester, medication: _medication, repository: repository);

      expect(find.text('Редагувати препарат'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'Метформін SR');
      await tapSave(tester);

      final saved = (await repository.loadMedications()).single;
      expect(saved.id, 'm1');
      expect(saved.name, 'Метформін SR');
    });

    testWidgets('видаляє препарат після підтвердження', (tester) async {
      final repository = MemoryHealthRepository();
      await repository.saveMedication(_medication);
      await openForm(tester, medication: _medication, repository: repository);

      await tester.tap(find.byTooltip('Видалити'));
      await tester.pumpAndSettle();
      expect(find.text('Видалити препарат?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Видалити'));
      await tester.pumpAndSettle();

      expect(await repository.loadMedications(), isEmpty);
      expect(find.text('result: true'), findsOneWidget);
    });

    testWidgets('скасування видалення залишає препарат', (tester) async {
      final repository = MemoryHealthRepository();
      await repository.saveMedication(_medication);
      await openForm(tester, medication: _medication, repository: repository);

      await tester.tap(find.byTooltip('Видалити'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Скасувати'));
      await tester.pumpAndSettle();

      expect(await repository.loadMedications(), hasLength(1));
      expect(find.text('Редагувати препарат'), findsOneWidget);
    });
  });
}

class _FormHost extends StatefulWidget {
  const _FormHost({required this.repository, this.medication});

  final MemoryHealthRepository repository;
  final Medication? medication;

  @override
  State<_FormHost> createState() => _FormHostState();
}

class _FormHostState extends State<_FormHost> {
  bool? _result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () async {
                final result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => MedicationFormScreen(
                      repository: widget.repository,
                      medication: widget.medication,
                    ),
                  ),
                );
                setState(() => _result = result);
              },
              child: const Text('Відкрити форму'),
            ),
            if (_result != null) Text('result: $_result'),
          ],
        ),
      ),
    );
  }
}
