import 'package:flutter/material.dart';

import '../../../core/app_settings.dart';
import '../../../core/app_sizes.dart';
import '../../../core/date_format.dart';
import '../../../core/navigation.dart';
import '../../../widgets/dose_status_chip.dart';
import '../auth/data/auth_repository.dart';
import '../auth/data/demo_auth_repository.dart';
import '../auth/domain/user_role.dart';
import '../auth/presentation/login_screen.dart';
import '../family/data/family_invite_service.dart';
import '../family/domain/family_link.dart';
import '../family/domain/reminder_alert.dart';
import '../family/presentation/family_screen.dart';
import '../health/data/demo_data.dart';
import '../health/data/health_repository.dart';
import '../health/data/memory_health_repository.dart';
import '../history/presentation/history_screen.dart';
import '../medicines/domain/dose_schedule.dart';
import '../medicines/domain/intake_record.dart';
import '../medicines/domain/medication.dart';
import '../medicines/presentation/medication_form_screen.dart';
import '../medicines/presentation/medications_screen.dart';
import '../settings/presentation/settings_screen.dart';
import '../wellbeing/domain/wellbeing_entry.dart';
import '../wellbeing/presentation/wellbeing_screen.dart';

/// Головний екран: розклад на сьогодні, самопочуття та родинний доступ.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.role,
    required this.repository,
    this.healthRepository,
    this.settingsController,
    this.inviteService,
    this.clock,
  });

  final UserRole role;
  final AuthRepository repository;
  final HealthRepository? healthRepository;
  final AppSettingsController? settingsController;
  final FamilyInviteService? inviteService;

  /// Дозволяє зафіксувати час у тестах.
  final DateTime Function()? clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HealthRepository _health =
      widget.healthRepository ?? MemoryHealthRepository();
  late final AppSettingsController _settings =
      widget.settingsController ?? AppSettingsController();
  late final FamilyInviteService _invites =
      widget.inviteService ?? MemoryFamilyInviteService();

  List<Medication> _medications = [];
  List<IntakeRecord> _intakes = [];
  List<WellbeingEntry> _wellbeing = [];
  List<ReminderAlert> _alerts = [];
  FamilyLink? _familyLink;
  bool _isLoading = true;

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final medications = await _health.loadMedications();
    final intakes = await _health.loadIntakes();
    final wellbeing = await _health.loadWellbeingEntries();
    final alerts = await _health.loadReminderAlerts();
    final familyLink = await _health.loadFamilyLink();
    if (!mounted) return;
    setState(() {
      _medications = medications;
      _intakes = intakes;
      _wellbeing = wellbeing;
      _alerts = alerts;
      _familyLink = familyLink;
      _isLoading = false;
    });
  }

  List<DoseOccurrence> get _todayDoses => DoseSchedule.forDay(
    day: _now,
    medications: _medications,
    intakes: _intakes,
    now: _now,
  );

  WellbeingEntry? get _todayWellbeing {
    final today = dateKey(_now);
    for (final entry in _wellbeing) {
      if (entry.date == today) return entry;
    }
    return null;
  }

  Future<void> _markTaken(DoseOccurrence dose) async {
    await _saveIntake(dose, IntakeStatus.taken);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${dose.medication.name}: прийом відмічено')),
    );
  }

  Future<void> _snooze(DoseOccurrence dose) async {
    await _saveIntake(
      dose,
      IntakeStatus.snoozed,
      snoozeUntil: _now.add(const Duration(minutes: 10)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Нагадаємо через 10 хвилин')));
  }

  Future<void> _skip(DoseOccurrence dose) async {
    await _saveIntake(dose, IntakeStatus.skipped);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Прийом позначено як пропущений')),
    );
  }

  Future<void> _saveIntake(
    DoseOccurrence dose,
    IntakeStatus status, {
    DateTime? snoozeUntil,
  }) async {
    await _health.saveIntake(
      IntakeRecord(
        medicationId: dose.medication.id,
        date: dose.date,
        time: dose.time,
        status: status,
        updatedAt: _now,
        snoozeUntil: snoozeUntil,
      ),
    );
    await _load();
  }

  Future<void> _openAddMedication() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MedicationFormScreen(repository: _health),
      ),
    );
    if (changed == true) await _load();
  }

  Future<void> _openMedications() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => MedicationsScreen(repository: _health)),
    );
    await _load();
  }

  Future<void> _openWellbeing() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WellbeingScreen(repository: _health)),
    );
    if (changed == true) await _load();
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => HistoryScreen(repository: _health)),
    );
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            SettingsScreen(controller: _settings, repository: _health),
      ),
    );
    await _load();
  }

  Future<void> _openFamily() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FamilyScreen(
          repository: _health,
          role: widget.role,
          inviteService: _invites,
        ),
      ),
    );
    await _load();
  }

  Future<void> _seedDemoData() async {
    final added = await DemoData.seed(_health);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added == 0
              ? 'Демонстраційні препарати вже додані'
              : 'Додано препаратів: $added',
        ),
      ),
    );
  }

  /// Надсилає пацієнту нагадування про пропущені прийоми.
  ///
  /// Повідомлення зберігається в тому самому локальному сховищі, тому
  /// пацієнт бачить його одразу після переходу на свою роль.
  Future<void> _sendReminder(List<DoseOccurrence> missed) async {
    if (missed.isEmpty) return;
    final caregiverName = _familyLink?.caregiverName?.trim();
    final details = missed
        .map((dose) => '${dose.time} · ${dose.medication.name}')
        .join(', ');
    await _health.saveReminderAlert(
      ReminderAlert(
        id: ReminderAlert.newId(),
        fromName: caregiverName == null || caregiverName.isEmpty
            ? 'Родич'
            : caregiverName,
        message: 'Не забудьте прийняти ліки: $details',
        createdAt: _now,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Нагадування надіслано пацієнту')),
    );
  }

  Future<void> _dismissAlert(ReminderAlert alert) async {
    await _health.deleteReminderAlert(alert.id);
    await _load();
  }

  /// Перемикання ролі в демо-режимі: дозволяє пройти сценарій
  /// «пацієнт створив код → опікун підключився» на одному пристрої.
  Future<void> _switchRole() async {
    final nextRole = widget.role == UserRole.patient
        ? UserRole.caregiver
        : UserRole.patient;
    await widget.repository.setRole(nextRole);
    if (!mounted) return;
    replaceScreen(
      context,
      HomeScreen(
        role: nextRole,
        repository: widget.repository,
        healthRepository: _health,
        settingsController: _settings,
        inviteService: _invites,
      ),
    );
  }

  Future<void> _signOut() async {
    await widget.repository.signOut();
    if (!mounted) return;
    replaceScreen(
      context,
      LoginScreen(
        repository: widget.repository,
        healthRepository: _health,
        settingsController: _settings,
        inviteService: _invites,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.role == UserRole.patient
              ? 'Medicine Tracker'
              : 'Панель опікуна',
        ),
        actions: [
          if (widget.repository is DemoAuthRepository)
            IconButton(
              tooltip: 'Змінити роль (демо)',
              onPressed: _switchRole,
              icon: const Icon(Icons.swap_horiz),
            ),
          IconButton(
            tooltip: 'Історія та звіт',
            onPressed: _openHistory,
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Налаштування',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Вийти',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddMedication,
        icon: const Icon(Icons.add),
        label: const Text('Додати ліки'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.screenPadding,
                  AppSizes.screenPadding,
                  96,
                ),
                children: [
                  Text(
                    'Вітаємо!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSizes.tinyGap),
                  Text('Ви увійшли як: ${widget.role.title}'),
                  const SizedBox(height: AppSizes.fieldGap),
                  if (widget.role == UserRole.patient)
                    ..._patientContent()
                  else
                    ..._caregiverContent(),
                ],
              ),
            ),
    );
  }

  List<Widget> _patientContent() {
    final doses = _todayDoses;
    final due = doses
        .where((dose) => dose.status == DoseStatus.due)
        .toList(growable: false);
    final missed = doses
        .where((dose) => dose.status == DoseStatus.missed)
        .toList(growable: false);
    return [
      if (_alerts.isNotEmpty) ...[
        _ReminderAlertCard(
          alert: _alerts.first,
          onDismiss: () => _dismissAlert(_alerts.first),
        ),
        const SizedBox(height: AppSizes.fieldGap),
      ],
      if (due.isNotEmpty) ...[
        _ReminderCard(dose: due.first, onTaken: () => _markTaken(due.first)),
        const SizedBox(height: AppSizes.fieldGap),
      ],
      if (missed.isNotEmpty) ...[
        _PatientMissedCard(missed: missed),
        const SizedBox(height: AppSizes.fieldGap),
      ],
      _sectionTitle('Прийоми на сьогодні'),
      if (doses.isEmpty)
        _EmptyDoses(onAdd: _openAddMedication, onDemo: _seedDemoData)
      else
        for (final dose in doses) ...[
          _DoseCard(
            dose: dose,
            onTaken: () => _markTaken(dose),
            onSnooze: () => _snooze(dose),
            onSkip: () => _skip(dose),
          ),
          const SizedBox(height: AppSizes.smallGap),
        ],
      const SizedBox(height: AppSizes.fieldGap),
      _wellbeingCard(),
      const SizedBox(height: AppSizes.smallGap),
      _familyCard(),
    ];
  }

  List<Widget> _caregiverContent() {
    final link = _familyLink;
    if (link == null || !link.isLinked) {
      return [
        Card(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.family_restroom,
                  size: 40,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSizes.smallGap),
                Text(
                  'Підключіться до профілю літньої людини',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSizes.tinyGap),
                const Text(
                  'Введіть код запрошення, щоб бачити розклад, '
                  'відмічати пропуски та допомагати з ліками.',
                ),
                const SizedBox(height: AppSizes.fieldGap),
                FilledButton.icon(
                  onPressed: _openFamily,
                  icon: const Icon(Icons.link),
                  label: const Text('Підключитися за кодом'),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    final doses = _todayDoses;
    final missed = doses
        .where((dose) => dose.status == DoseStatus.missed)
        .toList(growable: false);
    return [
      Card(
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person_outline)),
          title: Text(link.patientName),
          subtitle: Text('Підключено як ${link.caregiverName}'),
          trailing: const Icon(Icons.check_circle, color: Colors.green),
        ),
      ),
      if (missed.isNotEmpty) ...[
        const SizedBox(height: AppSizes.fieldGap),
        Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.fieldGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Пропущено прийомів: ${missed.length}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSizes.tinyGap),
                Text(
                  missed
                      .map((dose) => '${dose.medication.name} · ${dose.time}')
                      .join('\n'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: AppSizes.smallGap),
                FilledButton.icon(
                  onPressed: () => _sendReminder(missed),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Нагадати'),
                ),
              ],
            ),
          ),
        ),
      ],
      const SizedBox(height: AppSizes.fieldGap),
      _sectionTitle('Сьогоднішні прийоми'),
      if (doses.isEmpty)
        _EmptyDoses(
          onAdd: _openAddMedication,
          onDemo: _seedDemoData,
          title: 'Пацієнт ще не додав ліки',
        )
      else
        for (final dose in doses) ...[
          _ReadOnlyDoseCard(dose: dose),
          const SizedBox(height: AppSizes.smallGap),
        ],
      const SizedBox(height: AppSizes.fieldGap),
      OutlinedButton.icon(
        onPressed: _openMedications,
        icon: const Icon(Icons.edit_calendar_outlined),
        label: const Text('Керувати розкладом'),
      ),
    ];
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.smallGap),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _wellbeingCard() {
    final today = _todayWellbeing;
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.favorite_outline)),
        title: const Text('Самопочуття'),
        subtitle: Text(
          today == null
              ? 'Ще не записано сьогодні'
              : '${today.emojiForLevel} ${today.label}'
                    '${today.note.isEmpty ? '' : ' · ${today.note}'}',
        ),
        trailing: TextButton(
          onPressed: _openWellbeing,
          child: Text(today == null ? 'Записати' : 'Змінити'),
        ),
        onTap: _openWellbeing,
      ),
    );
  }

  Widget _familyCard() {
    final link = _familyLink;
    final String subtitle;
    if (link == null) {
      subtitle = 'Запросіть родича за одноразовим кодом';
    } else if (link.isLinked) {
      subtitle = 'Підключено: ${link.caregiverName}';
    } else {
      subtitle = 'Код ${link.code} очікує підключення';
    }
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.family_restroom)),
        title: const Text('Родинний доступ'),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: _openFamily,
      ),
    );
  }
}

enum _DoseAction { snooze, skip }

class _DoseCard extends StatelessWidget {
  const _DoseCard({
    required this.dose,
    required this.onTaken,
    required this.onSnooze,
    required this.onSkip,
  });

  final DoseOccurrence dose;
  final VoidCallback onTaken;
  final VoidCallback onSnooze;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.fieldGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(child: Icon(Icons.medication_outlined)),
                const SizedBox(width: AppSizes.smallGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dose.medication.name,
                        style: const TextStyle(
                          fontSize: AppSizes.titleFont,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${dose.time} · ${dose.medication.form.label} · '
                        '${dose.medication.dosage}',
                      ),
                      if (dose.medication.note.isNotEmpty)
                        Text(
                          dose.medication.note,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.smallGap),
                DoseStatusChip(status: dose.status),
              ],
            ),
            if (dose.status.isActionable) ...[
              const SizedBox(height: AppSizes.smallGap),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onTaken,
                      icon: const Icon(Icons.check),
                      label: const Text('Прийнято'),
                    ),
                  ),
                  const SizedBox(width: AppSizes.smallGap),
                  PopupMenuButton<_DoseAction>(
                    tooltip: 'Інші дії',
                    onSelected: (action) {
                      switch (action) {
                        case _DoseAction.snooze:
                          onSnooze();
                        case _DoseAction.skip:
                          onSkip();
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: _DoseAction.snooze,
                        child: Text('Відкласти на 10 хв'),
                      ),
                      PopupMenuItem(
                        value: _DoseAction.skip,
                        child: Text('Позначити пропущеним'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyDoseCard extends StatelessWidget {
  const _ReadOnlyDoseCard({required this.dose});

  final DoseOccurrence dose;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.medication_outlined),
        title: Text('${dose.time} · ${dose.medication.name}'),
        subtitle: Text(
          '${dose.medication.dosage} · ${dose.medication.form.label}',
        ),
        trailing: DoseStatusChip(status: dose.status),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.dose, required this.onTaken});

  final DoseOccurrence dose;
  final VoidCallback onTaken;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.fieldGap),
        child: Row(
          children: [
            Icon(Icons.notifications_active, color: scheme.onPrimaryContainer),
            const SizedBox(width: AppSizes.smallGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Час прийняти ліки',
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${dose.medication.name} · ${dose.time}',
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.smallGap),
            FilledButton(onPressed: onTaken, child: const Text('Прийнято')),
          ],
        ),
      ),
    );
  }
}

class _ReminderAlertCard extends StatelessWidget {
  const _ReminderAlertCard({required this.alert, required this.onDismiss});

  final ReminderAlert alert;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.fieldGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.mark_email_unread_outlined,
                  color: scheme.onTertiaryContainer,
                ),
                const SizedBox(width: AppSizes.smallGap),
                Expanded(
                  child: Text(
                    'Нагадування від ${alert.fromName}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: scheme.onTertiaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.tinyGap),
            Text(
              alert.message,
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onDismiss,
                child: const Text('Зрозуміло'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientMissedCard extends StatelessWidget {
  const _PatientMissedCard({required this.missed});

  final List<DoseOccurrence> missed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.fieldGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Пропущено прийомів: ${missed.length}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSizes.tinyGap),
            Text(
              missed
                  .map((dose) => '${dose.time} · ${dose.medication.name}')
                  .join('\n'),
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDoses extends StatelessWidget {
  const _EmptyDoses({
    required this.onAdd,
    required this.onDemo,
    this.title = 'На сьогодні прийомів немає',
  });

  final VoidCallback onAdd;
  final VoidCallback onDemo;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          children: [
            Icon(
              Icons.event_available_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSizes.smallGap),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSizes.tinyGap),
            const Text(
              'Додайте препарат і налаштуйте час прийому.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.fieldGap),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Додати препарат'),
            ),
            TextButton(
              onPressed: onDemo,
              child: const Text('Додати демонстраційні ліки'),
            ),
          ],
        ),
      ),
    );
  }
}
