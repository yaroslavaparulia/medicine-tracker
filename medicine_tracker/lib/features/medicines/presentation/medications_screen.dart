import 'package:flutter/material.dart';

import '../../../core/app_sizes.dart';
import '../../health/data/health_repository.dart';
import '../domain/medication.dart';
import 'medication_form_screen.dart';

/// Список препаратів із можливістю редагування та призупинення.
class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  List<Medication> _medications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final medications = await widget.repository.loadMedications();
    if (!mounted) return;
    setState(() {
      _medications = medications;
      _isLoading = false;
    });
  }

  Future<void> _openForm([Medication? medication]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MedicationFormScreen(
          repository: widget.repository,
          medication: medication,
        ),
      ),
    );
    if (changed == true) await _load();
  }

  Future<void> _togglePaused(Medication medication, bool active) async {
    await widget.repository.saveMedication(
      medication.copyWith(isPaused: !active),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мої ліки')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Додати'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _medications.isEmpty
          ? _EmptyMedications(onAdd: () => _openForm())
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.screenPadding,
                AppSizes.screenPadding,
                96,
              ),
              itemCount: _medications.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSizes.smallGap),
              itemBuilder: (context, index) {
                final medication = _medications[index];
                return _MedicationCard(
                  medication: medication,
                  onTap: () => _openForm(medication),
                  onActiveChanged: (active) =>
                      _togglePaused(medication, active),
                );
              },
            ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  const _MedicationCard({
    required this.medication,
    required this.onTap,
    required this.onActiveChanged,
  });

  final Medication medication;
  final VoidCallback onTap;
  final ValueChanged<bool> onActiveChanged;

  String get _schedule {
    final times = medication.times.join(', ');
    return '$times · ${medication.weekdaysLabel}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.fieldGap,
          vertical: AppSizes.smallGap,
        ),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(
            medication.form == MedicationForm.injection
                ? Icons.vaccines_outlined
                : Icons.medication_outlined,
            color: scheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          medication.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${medication.dosage} · $_schedule'
          '${medication.isPaused ? '\nПризупинено' : ''}',
        ),
        isThreeLine: medication.isPaused,
        trailing: Switch(
          value: !medication.isPaused,
          onChanged: onActiveChanged,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _EmptyMedications extends StatelessWidget {
  const _EmptyMedications({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.medication_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSizes.fieldGap),
            Text(
              'Ще немає препаратів',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.smallGap),
            const Text(
              'Додайте ліки та налаштуйте час прийому, '
              'щоб бачити розклад на головному екрані.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.fieldGap),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Додати препарат'),
            ),
          ],
        ),
      ),
    );
  }
}
