import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/core/date_format.dart';
import 'package:medicine_tracker/features/health/data/memory_health_repository.dart';
import 'package:medicine_tracker/features/wellbeing/domain/wellbeing_entry.dart';
import 'package:medicine_tracker/features/wellbeing/presentation/wellbeing_screen.dart';

void main() {
  testWidgets('без вибору стану показує помилку', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: WellbeingScreen(repository: MemoryHealthRepository())),
    );
    await tester.pumpAndSettle();

    final save = find.widgetWithText(FilledButton, 'Зберегти');
    await tester.scrollUntilVisible(
      save,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Оберіть, як ви почуваєтесь'), findsOneWidget);
  });

  testWidgets('зберігає самопочуття і повертає результат', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = MemoryHealthRepository();
    await tester.pumpWidget(
      MaterialApp(home: _WellbeingHost(repository: repository)),
    );
    await tester.tap(find.text('Відкрити самопочуття'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Добре'));
    await tester.enterText(find.byType(TextField), 'Легка втома');
    final save = find.widgetWithText(FilledButton, 'Зберегти');
    await tester.scrollUntilVisible(
      save,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();

    final entry = (await repository.loadWellbeingEntries()).single;
    expect(entry.date, dateKey(DateTime.now()));
    expect(entry.level, 4);
    expect(entry.note, 'Легка втома');
    expect(find.text('result: true'), findsOneWidget);
  });

  testWidgets('завантажує вже збережений запис за сьогодні', (tester) async {
    final repository = MemoryHealthRepository();
    await repository.saveWellbeingEntry(
      WellbeingEntry(date: dateKey(DateTime.now()), level: 2, note: 'важко'),
    );
    await tester.pumpWidget(
      MaterialApp(home: WellbeingScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('важко'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}

class _WellbeingHost extends StatefulWidget {
  const _WellbeingHost({required this.repository});

  final MemoryHealthRepository repository;

  @override
  State<_WellbeingHost> createState() => _WellbeingHostState();
}

class _WellbeingHostState extends State<_WellbeingHost> {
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
                    builder: (_) =>
                        WellbeingScreen(repository: widget.repository),
                  ),
                );
                setState(() => _result = result);
              },
              child: const Text('Відкрити самопочуття'),
            ),
            if (_result != null) Text('result: $_result'),
          ],
        ),
      ),
    );
  }
}
