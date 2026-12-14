import 'package:flutter/material.dart';

import '../../../core/app_settings.dart';
import '../../../core/app_sizes.dart';
import '../../health/data/demo_data.dart';
import '../../health/data/health_repository.dart';

/// Налаштування доступності та демонстраційні дані.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.repository,
  });

  final AppSettingsController controller;
  final HealthRepository repository;

  Future<void> _seedDemoData(BuildContext context) async {
    final added = await DemoData.seed(repository);
    if (!context.mounted) return;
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

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Medicine Tracker',
      applicationVersion: '1.0.0 (MVP)',
      applicationIcon: const Icon(Icons.medication, size: 48),
      children: const [
        Text(
          'Застосунок для нагадувань про ліки, контролю самопочуття '
          'та родинного піклування. Інтерфейс адаптовано для літніх '
          'користувачів: великий текст і зрозумілі дії.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Налаштування')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            children: [
              Text(
                'Розмір тексту',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.smallGap),
              SegmentedButton<double>(
                segments: const [
                  ButtonSegment(
                    value: AppSettingsController.normalFontScale,
                    label: Text('Звичайний'),
                  ),
                  ButtonSegment(
                    value: AppSettingsController.largeFontScale,
                    label: Text('Великий'),
                  ),
                  ButtonSegment(
                    value: AppSettingsController.extraLargeFontScale,
                    label: Text('Дуже великий'),
                  ),
                ],
                selected: {controller.fontScale},
                onSelectionChanged: (selection) {
                  controller.setFontScale(selection.first);
                },
              ),
              const SizedBox(height: AppSizes.fieldGap),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Високий контраст'),
                subtitle: const Text(
                  'Підсилює контраст тексту та фону для кращої читабельності',
                ),
                value: controller.highContrast,
                onChanged: controller.setHighContrast,
              ),
              const Divider(height: AppSizes.screenPadding),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.auto_awesome),
                title: const Text('Додати демонстраційні ліки'),
                subtitle: const Text(
                  'Три препарати з готовим розкладом для швидкого показу',
                ),
                onTap: () => _seedDemoData(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline),
                title: const Text('Про застосунок'),
                onTap: () => _showAbout(context),
              ),
              const SizedBox(height: AppSizes.fieldGap),
              Text(
                'Дані зберігаються локально на пристрої. '
                'Застосунок працює без мережі.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          );
        },
      ),
    );
  }
}
