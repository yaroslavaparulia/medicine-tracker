import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_sizes.dart';
import '../../auth/domain/user_role.dart';
import '../../health/data/demo_data.dart';
import '../../health/data/health_repository.dart';
import '../data/family_invite_service.dart';
import '../domain/family_link.dart';

/// Екран родинного доступу: генерація коду та підключення опікуна.
class FamilyScreen extends StatefulWidget {
  const FamilyScreen({
    super.key,
    required this.repository,
    required this.role,
    this.inviteService,
  });

  final HealthRepository repository;
  final UserRole role;

  /// Спільне сховище кодів. Якщо не передано, використовується пам’ять —
  /// цього достатньо для тестів і демо-режиму на одному пристрої.
  final FamilyInviteService? inviteService;

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _patientNameController = TextEditingController();
  final _random = Random();

  FamilyLink? _link;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  late final FamilyInviteService _invites =
      widget.inviteService ?? MemoryFamilyInviteService();

  bool get _isPatient => widget.role == UserRole.patient;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _patientNameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final local = await widget.repository.loadFamilyLink();
    if (!mounted) return;
    setState(() {
      _link = local;
      if (_patientNameController.text.trim().isEmpty) {
        _patientNameController.text = local?.patientName ?? '';
      }
      _isLoading = false;
    });

    // Якщо родич підключився з іншого пристрою, локальний запис ще не
    // знає про це. Підтягуємо актуальний стан зі спільного сховища.
    if (local == null) return;
    try {
      final remote = await _invites.find(local.code);
      if (!mounted) return;
      if (remote == null) {
        // Код створено до появи хмарної синхронізації або публікацію
        // перервано — пробуємо опублікувати ще раз, щоб він запрацював
        // на іншому пристрої. Підключені коди не перепубліковуємо.
        if (!local.isLinked) {
          try {
            await _invites.publish(local);
          } catch (_) {
            // Немає мережі або входу — код і далі діє локально.
          }
        }
        return;
      }
      if (remote.caregiverName != local.caregiverName) {
        await widget.repository.saveFamilyLink(remote);
        if (!mounted) return;
        setState(() => _link = remote);
      }
    } catch (_) {
      // Офлайн — залишаємо локальний стан.
    }
  }

  String _newCode() => (100000 + _random.nextInt(900000)).toString();

  String get _patientName {
    final value = _patientNameController.text.trim();
    return value.isEmpty ? 'Літня людина' : value;
  }

  Future<void> _generateCode() async {
    setState(() => _isSaving = true);
    final link = FamilyLink(
      code: _newCode(),
      patientName: _patientName,
      createdAt: DateTime.now(),
    );
    await widget.repository.saveFamilyLink(link);
    try {
      // Публікуємо код, щоб його можна було ввести на іншому пристрої.
      await _invites.publish(link);
    } catch (_) {
      // Без мережі код усе одно діє на цьому пристрої.
    }
    if (!mounted) return;
    setState(() {
      _link = link;
      _isSaving = false;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Код запрошення створено')));
  }

  Future<void> _requestNewCode() async {
    final link = _link;
    if (link == null) {
      await _generateCode();
      return;
    }
    if (link.isLinked) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Створити новий код?'),
          content: const Text(
            'Поточний родич буде відключений. Для підключення потрібно '
            'буде ввести новий код.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Скасувати'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Створити'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    try {
      await _invites.unpublish(link.code);
    } catch (_) {
      // Старий код у хмарі видалимо пізніше; локальний уже замінимо.
    }
    await _generateCode();
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Код скопійовано')));
  }

  Future<void> _linkCaregiver() async {
    final code = _codeController.text.trim();
    final name = _nameController.text.trim();
    if (code.length != 6) {
      setState(() => _error = 'Код складається з 6 цифр');
      return;
    }
    if (name.isEmpty) {
      setState(() => _error = 'Вкажіть, як до вас звертатися');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final local = _link;
    FamilyLink? link;

    // 1. Код уже є на цьому пристрої (пацієнт і родич в одному сховищі).
    if (local != null && local.matchesCode(code)) {
      link = local;
    } else {
      // 2. Код опубліковано з іншого пристрою — шукаємо у спільному сховищі.
      try {
        link = await _invites.find(code);
      } catch (_) {
        // Немає мережі або Firestore недоступний.
      }
      // 3. Демонстраційний код діє, лише коли жодного запрошення немає.
      if (link == null && local == null && code == '123456') {
        link = FamilyLink(
          code: code,
          patientName: 'Марія Іванівна',
          createdAt: DateTime.now(),
        );
        await DemoData.seed(widget.repository);
      }
    }

    if (link == null) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = 'Код недійсний. Попросіть пацієнта створити новий код.';
      });
      return;
    }

    final linked = link.withCaregiver(name);
    await widget.repository.saveFamilyLink(linked);
    try {
      await _invites.linkCaregiver(code, name);
    } catch (_) {
      // Локальний зв’язок збережено; хмарний оновимо, коли буде мережа.
    }
    if (!mounted) return;
    setState(() {
      _link = linked;
      _isSaving = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Профіль пацієнта підключено')),
    );
  }

  Future<void> _unlinkCaregiver() async {
    final link = _link;
    if (link == null) return;
    await widget.repository.saveFamilyLink(link.withoutCaregiver());
    try {
      await _invites.unlink(link.code);
    } catch (_) {
      // Офлайн — достатньо локального відключення.
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Родинний доступ')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                children: _isPatient ? _patientContent() : _caregiverContent(),
              ),
            ),
    );
  }

  List<Widget> _patientContent() {
    final link = _link;
    if (link == null) {
      return [
        const _InfoCard(
          icon: Icons.people_outline,
          title: 'Запросіть родича',
          text:
              'Створіть одноразовий код і передайте його близькій людині. '
              'За кодом вона підключиться до вашого розкладу та '
              'отримуватиме сповіщення про пропущені прийоми.',
        ),
        const SizedBox(height: AppSizes.fieldGap),
        TextField(
          controller: _patientNameController,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Ваше ім’я для родича',
            hintText: 'Наприклад, Марія Іванівна',
          ),
        ),
        const SizedBox(height: AppSizes.fieldGap),
        FilledButton.icon(
          onPressed: _isSaving ? null : _generateCode,
          icon: const Icon(Icons.qr_code_2),
          label: const Text('Створити код запрошення'),
        ),
      ];
    }

    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            children: [
              const Text('Код запрошення'),
              const SizedBox(height: AppSizes.smallGap),
              SelectableText(
                link.code,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  letterSpacing: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSizes.smallGap),
              Text(
                link.isLinked
                    ? 'Підключено: ${link.caregiverName}'
                    : 'Код ще не використано',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSizes.smallGap),
              TextButton.icon(
                onPressed: () => _copyCode(link.code),
                icon: const Icon(Icons.copy),
                label: const Text('Скопіювати код'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: AppSizes.fieldGap),
      if (link.isLinked)
        OutlinedButton.icon(
          onPressed: _unlinkCaregiver,
          icon: const Icon(Icons.link_off),
          label: const Text('Відключити родича'),
        ),
      const SizedBox(height: AppSizes.smallGap),
      TextButton.icon(
        onPressed: _isSaving ? null : _requestNewCode,
        icon: const Icon(Icons.refresh),
        label: const Text('Створити новий код'),
      ),
      const SizedBox(height: AppSizes.fieldGap),
      const _InfoCard(
        icon: Icons.info_outline,
        title: 'Як це працює',
        text:
            'Код діє, доки ви не створите новий. Після підключення '
            'родич бачить статус сьогоднішніх прийомів і отримує '
            'сповіщення про пропуски.',
      ),
    ];
  }

  List<Widget> _caregiverContent() {
    final link = _link;
    if (link != null && link.isLinked) {
      return [
        _InfoCard(
          icon: Icons.family_restroom,
          title: link.patientName,
          text:
              'Підключено як ${link.caregiverName}. '
              'Ви бачите сьогоднішній розклад і пропущені прийоми.',
        ),
        const SizedBox(height: AppSizes.fieldGap),
        OutlinedButton.icon(
          onPressed: _unlinkCaregiver,
          icon: const Icon(Icons.link_off),
          label: const Text('Від’єднатися'),
        ),
      ];
    }

    return [
      const _InfoCard(
        icon: Icons.vpn_key_outlined,
        title: 'Підключення до пацієнта',
        text:
            'Введіть шестизначний код, який створила літня людина '
            'у своєму профілі. Для демонстрації можна використати '
            'код 123456.',
      ),
      const SizedBox(height: AppSizes.fieldGap),
      TextField(
        controller: _codeController,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        decoration: const InputDecoration(
          labelText: 'Код запрошення',
          hintText: '123456',
        ),
      ),
      const SizedBox(height: AppSizes.fieldGap),
      TextField(
        controller: _nameController,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          labelText: 'Ваше ім’я',
          hintText: 'Наприклад, Олена',
        ),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: AppSizes.smallGap),
          child: Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      const SizedBox(height: AppSizes.fieldGap),
      FilledButton.icon(
        onPressed: _isSaving ? null : _linkCaregiver,
        icon: const Icon(Icons.link),
        label: Text(_isSaving ? 'Підключення…' : 'Підключитися'),
      ),
    ];
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: scheme.primary),
            const SizedBox(height: AppSizes.smallGap),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSizes.tinyGap),
            Text(text),
          ],
        ),
      ),
    );
  }
}
