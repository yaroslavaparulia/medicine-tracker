import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../core/app_sizes.dart';
import '../../../core/date_format.dart';
import '../../../widgets/dose_status_chip.dart';
import '../../family/domain/family_link.dart';
import '../../health/data/health_repository.dart';
import '../../medicines/domain/dose_schedule.dart';
import '../../medicines/domain/intake_record.dart';
import '../../medicines/domain/medication.dart';
import '../../wellbeing/domain/wellbeing_entry.dart';
import '../data/health_report_builder.dart';

/// Історія прийомів і самопочуття за останні 7 днів з експортом у PDF.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const int _days = 7;

  List<Medication> _medications = [];
  List<IntakeRecord> _intakes = [];
  List<WellbeingEntry> _wellbeing = [];
  FamilyLink? _familyLink;
  bool _isLoading = true;
  bool _isExporting = false;

  DateTime get _now => DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final medications = await widget.repository.loadMedications();
    final intakes = await widget.repository.loadIntakes();
    final wellbeing = await widget.repository.loadWellbeingEntries();
    final familyLink = await widget.repository.loadFamilyLink();
    if (!mounted) return;
    setState(() {
      _medications = medications;
      _intakes = intakes;
      _wellbeing = wellbeing;
      _familyLink = familyLink;
      _isLoading = false;
    });
  }

  /// Призупинені препарати не показуємо в поточному розкладі, але їхні
  /// вже зроблені прийоми мають залишатися в історії та PDF-звіті.
  List<DoseOccurrence> _dosesForDay(DateTime day) {
    final doses = DoseSchedule.forDay(
      day: day,
      medications: _medications,
      intakes: _intakes,
      now: _now,
      includePaused: true,
    );
    return doses
        .where((dose) => !dose.medication.isPaused || dose.record != null)
        .toList(growable: false);
  }

  List<DoseOccurrence> get _doses => [
    for (final day in lastDays(_now, _days)) ..._dosesForDay(day),
  ];

  WellbeingEntry? _wellbeingFor(String date) {
    for (final entry in _wellbeing) {
      if (entry.date == date) return entry;
    }
    return null;
  }

  Future<void> _exportPdf() async {
    setState(() => _isExporting = true);
    try {
      final period = {for (final day in lastDays(_now, _days)) dateKey(day)};
      final wellbeing = _wellbeing
          .where((entry) => period.contains(entry.date))
          .toList(growable: false);
      final bytes = await buildHealthReport(
        patientName: _familyLink?.patientName ?? 'Пацієнт',
        doses: _doses,
        wellbeing: wellbeing,
        generatedAt: _now,
      );
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'medicine-tracker-${dateKey(_now)}.pdf',
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('PDF-звіт сформовано')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не вдалося сформувати PDF: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Історія та звіт'),
        actions: [
          IconButton(
            tooltip: 'Експорт PDF',
            onPressed: _isLoading || _isExporting ? null : _exportPdf,
            icon: _isExporting
                ? const SizedBox(
                    width: AppSizes.spinnerSize,
                    height: AppSizes.spinnerSize,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              children: [
                Text(
                  'Останні $_days днів',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSizes.smallGap),
                const Text(
                  'Тут зібрано прийоми ліків і записи самопочуття. '
                  'Експорт PDF можна передати лікарю.',
                ),
                const SizedBox(height: AppSizes.fieldGap),
                for (final day in lastDays(_now, _days)) ...[
                  _DaySection(
                    day: day,
                    doses: _dosesForDay(day),
                    wellbeing: _wellbeingFor(dateKey(day)),
                  ),
                  const SizedBox(height: AppSizes.fieldGap),
                ],
              ],
            ),
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({
    required this.day,
    required this.doses,
    required this.wellbeing,
  });

  final DateTime day;
  final List<DoseOccurrence> doses;
  final WellbeingEntry? wellbeing;

  @override
  Widget build(BuildContext context) {
    if (doses.isEmpty && wellbeing == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.event_busy),
          title: Text(formatDate(day)),
          subtitle: const Text('Немає записів'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.fieldGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${formatDate(day)}, ${weekdayFullName(day.weekday)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (wellbeing != null) ...[
              const SizedBox(height: AppSizes.smallGap),
              Row(
                children: [
                  Text(
                    wellbeing!.emojiForLevel,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: AppSizes.smallGap),
                  Expanded(
                    child: Text(
                      'Самопочуття: ${wellbeing!.label}'
                      '${wellbeing!.note.isEmpty ? '' : ' · ${wellbeing!.note}'}',
                    ),
                  ),
                ],
              ),
            ],
            for (final dose in doses) ...[
              const Divider(),
              Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: Text(
                      dose.time,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${dose.medication.name} · ${dose.medication.dosage}',
                    ),
                  ),
                  DoseStatusChip(status: dose.status),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
