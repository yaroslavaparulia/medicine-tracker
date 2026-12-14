import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_settings.dart';
import 'core/app_sizes.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/demo_auth_repository.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/domain/user_role.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/family/data/family_invite_service.dart';
import 'features/family/data/firestore_family_invite_service.dart';
import 'features/health/data/health_repository.dart';
import 'features/health/data/local_health_repository.dart';
import 'features/health/data/memory_health_repository.dart';
import 'features/home/home_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final settings = AppSettingsController(preferences: preferences);
  await settings.load();
  final health = await LocalHealthRepository.create(preferences: preferences);
  final auth = await _createAuthRepository();

  runApp(
    MedicineTrackerApp(
      repository: auth,
      healthRepository: health,
      settingsController: settings,
      // Коди запрошення працюють між пристроями лише з Firebase; у
      // демо-режимі достатньо сховища в пам’яті одного запуску.
      inviteService: auth is FirebaseAuthRepository
          ? FirestoreFamilyInviteService()
          : MemoryFamilyInviteService(),
    ),
  );
}

/// Firebase Auth підтримується на Android, iOS, macOS і web.
///
/// На Windows/Linux офіційного плагіна немає, тому застосунок
/// автоматично переходить у демо-режим — інакше звичайний `flutter run`
/// на десктопі падав би під час старту.
Future<AuthRepository> _createAuthRepository() async {
  if (!_firebaseAuthSupported) return DemoAuthRepository();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return FirebaseAuthRepository();
  } catch (error) {
    debugPrint('Firebase недоступний, увімкнено демо-режим: $error');
    return DemoAuthRepository();
  }
}

bool get _firebaseAuthSupported {
  if (kIsWeb) return true;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.macOS => true,
    _ => false,
  };
}

class MedicineTrackerApp extends StatefulWidget {
  const MedicineTrackerApp({
    super.key,
    required this.repository,
    this.healthRepository,
    this.settingsController,
    this.inviteService,
    this.initialRole,
  });

  final AuthRepository repository;
  final HealthRepository? healthRepository;
  final AppSettingsController? settingsController;
  final FamilyInviteService? inviteService;

  /// Якщо задано, застосунок відкривається одразу на головному екрані.
  /// Використовується демо-режимом `main_demo.dart`.
  final UserRole? initialRole;

  @override
  State<MedicineTrackerApp> createState() => _MedicineTrackerAppState();
}

class _MedicineTrackerAppState extends State<MedicineTrackerApp> {
  late final AppSettingsController _settings =
      widget.settingsController ?? AppSettingsController();
  late final HealthRepository _health =
      widget.healthRepository ?? MemoryHealthRepository();
  late final FamilyInviteService _invites =
      widget.inviteService ?? MemoryFamilyInviteService();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        final colorScheme = ColorScheme.fromSeed(
          seedColor: Colors.teal,
          contrastLevel: _settings.highContrast ? 1 : 0,
        );
        return MaterialApp(
          title: 'Medicine Tracker',
          debugShowCheckedModeBanner: false,
          locale: const Locale('uk'),
          supportedLocales: const [Locale('uk')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(_settings.fontScale)),
            child: child!,
          ),
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: colorScheme,
            // Великий основний текст і кнопки (NFR: ≥ 18 sp, ≥ 48 dp).
            textTheme: const TextTheme(
              bodyLarge: TextStyle(fontSize: AppSizes.bodyFont),
              bodyMedium: TextStyle(fontSize: AppSizes.bodyFont),
              bodySmall: TextStyle(fontSize: 16),
              titleMedium: TextStyle(
                fontSize: AppSizes.bodyFont,
                fontWeight: FontWeight.w600,
              ),
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
                textStyle: const TextStyle(fontSize: AppSizes.bodyFont),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
                textStyle: const TextStyle(fontSize: AppSizes.bodyFont),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, AppSizes.buttonHeight),
                textStyle: const TextStyle(fontSize: AppSizes.bodyFont),
              ),
            ),
          ),
          home: widget.initialRole == null
              ? LoginScreen(
                  repository: widget.repository,
                  healthRepository: _health,
                  settingsController: _settings,
                  inviteService: _invites,
                )
              : HomeScreen(
                  role: widget.initialRole!,
                  repository: widget.repository,
                  healthRepository: _health,
                  settingsController: _settings,
                  inviteService: _invites,
                ),
        );
      },
    );
  }
}
