import 'package:flutter/material.dart';

import '../../home/home_placeholder.dart';
import '../data/auth_repository.dart';
import '../domain/user_role.dart';
import 'auth_action_state.dart';

/// Екран вибору ролі, який відкривається після реєстрації.
class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key, required this.repository});

  final AuthRepository repository;

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with AuthActionState<RoleSelectionScreen> {
  Future<void> _selectRole(UserRole role) async {
    final success = await runAuthAction(() => widget.repository.setRole(role));
    if (!success || !mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HomePlaceholder(role: role, repository: widget.repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Оберіть свою роль')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final role in UserRole.values) ...[
                FilledButton.tonal(
                  onPressed: isLoading ? null : () => _selectRole(role),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [
                        Text(role.title, style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 4),
                        Text(role.description),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (errorMessage != null)
                Text(
                  errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
