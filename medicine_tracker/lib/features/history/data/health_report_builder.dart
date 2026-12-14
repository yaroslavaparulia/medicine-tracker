import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/date_format.dart';
import '../../medicines/domain/dose_schedule.dart';
import '../../wellbeing/domain/wellbeing_entry.dart';

/// Формує PDF-звіт для лікаря з історією прийомів і самопочуття.
///
/// Використовує вбудований шрифт Roboto з кирилицею, тому звіт
/// однаково виглядає на всіх платформах і не потребує мережі.
Future<Uint8List> buildHealthReport({
  required String patientName,
  required List<DoseOccurrence> doses,
  required List<WellbeingEntry> wellbeing,
  required DateTime generatedAt,
}) async {
  final regularData = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
  final boldData = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
  final regular = pw.Font.ttf(regularData);
  final bold = pw.Font.ttf(boldData);
  final theme = pw.ThemeData.withFont(base: regular, bold: bold);

  final document = pw.Document(
    theme: theme,
    title: 'Звіт Medicine Tracker',
    author: 'Medicine Tracker',
  );

  final taken = doses.where((dose) => dose.status == DoseStatus.taken).length;
  final missed = doses
      .where(
        (dose) =>
            dose.status == DoseStatus.missed ||
            dose.status == DoseStatus.skipped,
      )
      .length;

  final rows = doses.map((dose) {
    return [
      formatDate(dose.scheduledAt),
      dose.time,
      dose.medication.name,
      dose.medication.dosage,
      dose.status.label,
    ];
  }).toList();

  final wellbeingRows = wellbeing.map((entry) {
    return [
      formatDateFromKey(entry.date),
      '${entry.emojiForLevel} ${entry.label}',
      entry.note.isEmpty ? '—' : entry.note,
    ];
  }).toList();

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) => [
        pw.Header(
          level: 0,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Medicine Tracker',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Сформовано: ${formatDate(generatedAt)} ${timeKey(generatedAt)}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Звіт про прийом ліків',
          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Пацієнт: $patientName',
          style: const pw.TextStyle(fontSize: 12),
        ),
        pw.SizedBox(height: 12),
        pw.Row(
          children: [
            _summaryBox('Прийомів', doses.length.toString()),
            pw.SizedBox(width: 8),
            _summaryBox('Прийнято', taken.toString()),
            pw.SizedBox(width: 8),
            _summaryBox('Пропущено', missed.toString()),
            pw.SizedBox(width: 8),
            _summaryBox(
              'Самопочуття',
              wellbeing.isEmpty ? '—' : '${wellbeing.length} запис(ів)',
            ),
          ],
        ),
        pw.SizedBox(height: 16),
        pw.Text(
          'Історія прийомів',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        if (rows.isEmpty)
          pw.Text(
            'Запитів за період немає.',
            style: const pw.TextStyle(fontSize: 11),
          )
        else
          pw.TableHelper.fromTextArray(
            headers: const ['Дата', 'Час', 'Препарат', 'Дозування', 'Статус'],
            data: rows,
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 10),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 4,
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.2),
              1: const pw.FlexColumnWidth(0.8),
              2: const pw.FlexColumnWidth(2.2),
              3: const pw.FlexColumnWidth(1.2),
              4: const pw.FlexColumnWidth(1.2),
            },
          ),
        pw.SizedBox(height: 16),
        pw.Text(
          'Самопочуття',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        if (wellbeingRows.isEmpty)
          pw.Text(
            'Записів самопочуття немає.',
            style: const pw.TextStyle(fontSize: 11),
          )
        else
          pw.TableHelper.fromTextArray(
            headers: const ['Дата', 'Стан', 'Нотатка'],
            data: wellbeingRows,
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 10),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 4,
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.2),
              1: const pw.FlexColumnWidth(1.5),
              2: const pw.FlexColumnWidth(3),
            },
          ),
        pw.SizedBox(height: 20),
        pw.Divider(),
        pw.Text(
          'Звіт сформовано автоматично застосунком Medicine Tracker. '
          'Дані призначені для інформування лікаря та не замінюють '
          'медичну консультацію.',
          style: const pw.TextStyle(fontSize: 9),
        ),
      ],
    ),
  );

  return document.save();
}

pw.Widget _summaryBox(String label, String value) {
  return pw.Expanded(
    child: pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: PdfColors.teal50,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
          pw.SizedBox(height: 2),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    ),
  );
}
