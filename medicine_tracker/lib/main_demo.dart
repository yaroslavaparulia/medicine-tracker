import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_settings.dart';
import 'features/auth/data/demo_auth_repository.dart';
import 'features/auth/domain/user_role.dart';
import 'features/family/data/family_invite_service.dart';
import 'features/health/data/demo_data.dart';
import 'features/health/data/local_health_repository.dart';
import 'main.dart';

/// Демонстраційний запуск без Firebase.
///
/// Дані зберігаються локально, тому код запрошення, створений у ролі
/// пацієнта, можна ввести після перезапуску в ролі опікуна.
///
/// ```powershell
/// flutter run -t lib/main_demo.dart
/// flutter run -t lib/main_demo.dart --dart-define=DEMO_ROLE=caregiver
/// ```
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const roleName = String.fromEnvironment('DEMO_ROLE', defaultValue: 'patient');
  final role = UserRole.fromName(roleName) ?? UserRole.patient;

  final preferences = await SharedPreferences.getInstance();
  final settings = AppSettingsController(preferences: preferences);
  await settings.load();
  final health = await LocalHealthRepository.create(preferences: preferences);
  await DemoData.seed(health, withFamilyLink: true);

  runApp(
    MedicineTrackerApp(
      repository: DemoAuthRepository(initialRole: role),
      healthRepository: health,
      settingsController: settings,
      inviteService: MemoryFamilyInviteService(),
      initialRole: role,
    ),
  );
}
