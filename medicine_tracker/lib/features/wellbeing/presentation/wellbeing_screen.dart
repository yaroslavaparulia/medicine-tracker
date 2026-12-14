import 'package:flutter/material.dart';

import '../../../core/app_sizes.dart';
import '../../../core/date_format.dart';
import '../../health/data/health_repository.dart';
import '../domain/wellbeing_entry.dart';

/// Щоденний запис самопочуття за п’ятибальною шкалою.
class WellbeingScreen extends StatefulWidget {
  const WellbeingScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<WellbeingScreen> createState() => _WellbeingScreenState();
}

class _WellbeingScreenState extends State<WellbeingScreen> {
  final _noteController = TextEditingController();
  int? _level;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadToday() async {
    final entries = await widget.repository.loadWellbeingEntries();
    final today = dateKey(DateTime.now());
    WellbeingEntry? current;
    for (final entry in entries) {
      if (entry.date == today) {
        current = entry;
        break;
      }
    }
    if (!mounted) return;
    setState(() {
      _level = current?.level;
      _noteController.text = current?.note ?? '';
      _isLoading = false;
    });
  }

  Future<void> _save() async {
    if (_level == null) {
      setState(() => _error = 'Оберіть, як ви почуваєтесь');
      return;
    }
    setState(() {
      _error = null;
      _isSaving = true;
    });
    await widget.repository.saveWellbeingEntry(
      WellbeingEntry(
        date: dateKey(DateTime.now()),
        level: _level!,
        note: _noteController.text.trim(),
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Самопочуття')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                children: [
                  Text(
                    'Як ви почуваєтесь сьогодні?',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSizes.fieldGap),
                  for (var level = 1; level <= 5; level++) ...[
                    _WellbeingOption(
                      level: level,
                      selected: _level == level,
                      onTap: () => setState(() {
                        _level = level;
                        _error = null;
                      }),
                    ),
                    const SizedBox(height: AppSizes.smallGap),
                  ],
                  const SizedBox(height: AppSizes.smallGap),
                  TextField(
                    controller: _noteController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Нотатка (необов’язково)',
                      hintText: 'Наприклад, легке запаморочення після обіду',
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSizes.smallGap),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSizes.fieldGap),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: const Icon(Icons.check),
                    label: Text(_isSaving ? 'Збереження…' : 'Зберегти'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _WellbeingOption extends StatelessWidget {
  const _WellbeingOption({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final int level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? scheme.primaryContainer
          : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.fieldGap,
            vertical: AppSizes.roleButtonPadding,
          ),
          child: Row(
            children: [
              Text(
                WellbeingEntry.emojiFor(level),
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: AppSizes.fieldGap),
              Expanded(
                child: Text(
                  WellbeingEntry.labelFor(level),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
