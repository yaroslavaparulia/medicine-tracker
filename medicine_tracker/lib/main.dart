import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import './features/auth/data/auth_repository.dart';
import './features/auth/data/firebase_auth_repository.dart';
import './features/auth/presentation/login_screen.dart';
import './firebase_options.dart'; // створюється командою `flutterfire configure`

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MedicineTrackerApp(repository: FirebaseAuthRepository()));
}

class MedicineTrackerApp extends StatelessWidget {
  const MedicineTrackerApp({super.key, required this.repository});

  final AuthRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medicine Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        // Крупні елементи для літніх користувачів (NFR: ≥ 18 sp, ≥ 48 dp).
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 18),
          bodyMedium: TextStyle(fontSize: 18),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            textStyle: const TextStyle(fontSize: 18),
          ),
        ),
      ),
      home: LoginScreen(repository: repository),
    );
  }
}
