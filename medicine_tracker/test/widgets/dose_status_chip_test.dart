import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/features/medicines/domain/dose_schedule.dart';
import 'package:medicine_tracker/widgets/dose_status_chip.dart';

void main() {
  testWidgets('DoseStatusChip показує підпис для кожного статусу', (
    tester,
  ) async {
    for (final status in DoseStatus.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DoseStatusChip(status: status)),
        ),
      );

      expect(find.text(status.label), findsOneWidget);
    }
  });
}
