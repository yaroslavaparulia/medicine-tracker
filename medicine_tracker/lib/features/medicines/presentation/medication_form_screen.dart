import 'package:flutter/material.dart';

import '../../../core/app_sizes.dart';
import '../../../core/date_format.dart';
import '../../health/data/health_repository.dart';
import '../domain/medication.dart';

/// Форма додавання та редагування препарату.
///
/// Мінімальний набір полів відповідає FR-05–FR-07: назва, дозування,
/// форма випуску, час прийому, дні тижня та примітка.
class MedicationFormScreen extends StatefulWidget {
  const MedicationFormScreen({
    super.key,
    required this.repository,
    this.medication,
  });

  final HealthRepository repository;
  final Medication? medication;

  @override
  State<MedicationFormScreen> createState() => _MedicationFormScreenState();
}

class _MedicationFormScreenState extends State<MedicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _noteController = TextEditingController();

  late MedicationForm _form;
  late List<TimeOfDay> _times;
  late Set<int> _weekdays;
  late bool _isPaused;

  bool _timesError = false;
  bool _weekdaysError = false;
  bool _isSaving = false;

  bool get _isEditing => widget.medication != null;

  @override
  void initState() {
    super.initState();
    final medication = widget.medication;
    _nameController.text = medication?.name ?? '';
    _dosageController.text = medication?.dosage ?? '';
    _noteController.text = medication?.note ?? '';
    _form = medication?.form ?? MedicationForm.tablet;
    _times =
        medication?.times.map(_parseTime).toList() ??
        [const TimeOfDay(hour: 8, minute: 0)];
    _weekdays = {
      ...(medication?.weekdays ?? const {1, 2, 3, 4, 5, 6, 7}),
    };
    _isPaused = medication?.isPaused ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? 8,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
  }

  String _timeLabel(TimeOfDay time) =>
      '${twoDigits(time.hour)}:${twoDigits(time.minute)}';

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _times.isEmpty
          ? const TimeOfDay(hour: 8, minute: 0)
          : _times.last,
    );
    if (picked == null) return;
    final exists = _times.any(
      (time) => time.hour == picked.hour && time.minute == picked.minute,
    );
    if (exists) return;
    setState(() {
      _times.add(picked);
      _times.sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );
      _timesError = false;
    });
  }

  Future<void> _save() async {
    final formIsValid = _formKey.currentState!.validate();
    setState(() {
      _timesError = _times.isEmpty;
      _weekdaysError = _weekdays.isEmpty;
    });
    if (!formIsValid || _times.isEmpty || _weekdays.isEmpty) return;

    setState(() => _isSaving = true);
    final medication = Medication(
      id: widget.medication?.id ?? Medication.newId(),
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      form: _form,
      note: _noteController.text.trim(),
      times: _times.map(_timeLabel).toList()..sort(),
      weekdays: _weekdays,
      isPaused: _isPaused,
    );
    await widget.repository.saveMedication(medication);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалити препарат?'),
        content: Text(
          '«${widget.medication!.name}» та історія його прийомів будуть видалені.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.repository.deleteMedication(widget.medication!.id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редагувати препарат' : 'Новий препарат'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Видалити',
              onPressed: _isSaving ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Назва препарату',
                  hintText: 'Наприклад, Метформін',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Введіть назву препарату'
                    : null,
              ),
              const SizedBox(height: AppSizes.fieldGap),
              TextFormField(
                controller: _dosageController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Дозування',
                  hintText: 'Наприклад, 500 мг',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Введіть дозування'
                    : null,
              ),
              const SizedBox(height: AppSizes.fieldGap),
              DropdownButtonFormField<MedicationForm>(
                initialValue: _form,
                decoration: const InputDecoration(labelText: 'Форма випуску'),
                items: [
                  for (final form in MedicationForm.values)
                    DropdownMenuItem(value: form, child: Text(form.label)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _form = value);
                },
              ),
              const SizedBox(height: AppSizes.fieldGap),
              Text(
                'Час прийому',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSizes.smallGap),
              Wrap(
                spacing: AppSizes.smallGap,
                runSpacing: AppSizes.smallGap,
                children: [
                  for (final time in _times)
                    InputChip(
                      label: Text(_timeLabel(time)),
                      onDeleted: () {
                        setState(() => _times.remove(time));
                      },
                    ),
                  OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.alarm_add),
                    label: const Text('Додати час'),
                  ),
                ],
              ),
              if (_timesError)
                Padding(
                  padding: const EdgeInsets.only(top: AppSizes.smallGap),
                  child: Text(
                    'Додайте хоча б один час прийому',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: AppSizes.fieldGap),
              Text('Дні тижня', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSizes.smallGap),
              Wrap(
                spacing: AppSizes.smallGap,
                runSpacing: AppSizes.smallGap,
                children: [
                  for (var day = 1; day <= 7; day++)
                    FilterChip(
                      label: Text(weekdayName(day)),
                      selected: _weekdays.contains(day),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _weekdays.add(day);
                          } else {
                            _weekdays.remove(day);
                          }
                          _weekdaysError = false;
                        });
                      },
                    ),
                ],
              ),
              if (_weekdaysError)
                Padding(
                  padding: const EdgeInsets.only(top: AppSizes.smallGap),
                  child: Text(
                    'Виберіть хоча б один день',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: AppSizes.fieldGap),
              TextFormField(
                controller: _noteController,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Примітка (необов’язково)',
                  hintText: 'Наприклад, після їжі',
                ),
              ),
              const SizedBox(height: AppSizes.smallGap),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Призупинити прийом'),
                subtitle: const Text(
                  'Препарат залишиться в списку, але не в розкладі',
                ),
                value: _isPaused,
                onChanged: (value) => setState(() => _isPaused = value),
              ),
              const SizedBox(height: AppSizes.fieldGap),
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: AppSizes.spinnerSize,
                        height: AppSizes.spinnerSize,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Збереження…' : 'Зберегти'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
