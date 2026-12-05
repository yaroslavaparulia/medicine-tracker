import 'package:flutter/material.dart';

import '../auth/data/auth_repository.dart';
import '../auth/domain/user_role.dart';
import '../auth/presentation/login_screen.dart';

/// Тимчасовий головний екран. Замінюється реальним екраном у US-002.
class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({super.key, required this.role, required this.repository});

  final UserRole role;
  final AuthRepository repository;

  Future<void> _signOut(BuildContext context) async {
    await repository.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(repository: repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Tracker'),
        actions: [
          IconButton(
            tooltip: 'Вийти',
            icon: const Icon(Icons.logout),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Ви увійшли як: ${role.title}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
