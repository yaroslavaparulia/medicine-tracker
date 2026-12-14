import 'package:flutter/material.dart';

import '../../../core/app_settings.dart';
import '../../../core/app_sizes.dart';
import '../../../core/navigation.dart';
import '../../../widgets/auth_error_text.dart';
import '../../family/data/family_invite_service.dart';
import '../../health/data/health_repository.dart';
import '../../home/home_placeholder.dart';
import '../data/auth_repository.dart';
import '../domain/user_role.dart';
import 'auth_action_state.dart';

/// Екран вибору ролі, який відкривається після реєстрації.
class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({
    super.key,
    required this.repository,
    this.healthRepository,
    this.settingsController,
    this.inviteService,
  });

  final AuthRepository repository;
  final HealthRepository? healthRepository;
  final AppSettingsController? settingsController;
  final FamilyInviteService? inviteService;

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with AuthActionState<RoleSelectionScreen> {
  Future<void> _selectRole(UserRole role) async {
    final success = await runAuthAction(() => widget.repository.setRole(role));
    if (!success || !mounted) return;
    replaceScreen(
      context,
      HomePlaceholder(
        role: role,
        repository: widget.repository,
        healthRepository: widget.healthRepository,
        settingsController: widget.settingsController,
        inviteService: widget.inviteService,
      ),
    );
  }

  Widget _roleButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final role in UserRole.values) ...[
          _RoleButton(
            role: role,
            onPressed: isLoading ? null : () => _selectRole(role),
          ),
          const SizedBox(height: AppSizes.fieldGap),
        ],
      ],
    );
  }

  Widget _status() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthErrorText(errorMessage),
        if (isLoading)
          const Padding(
            padding: EdgeInsets.only(top: AppSizes.fieldGap),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Оберіть свою роль')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_roleButtons(), _status()],
          ),
        ),
      ),
    );
  }
}

/// Велика кнопка вибору ролі з назвою та коротким описом.
class _RoleButton extends StatelessWidget {
  const _RoleButton({required this.role, required this.onPressed});

  final UserRole role;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.roleButtonPadding,
        ),
        child: Column(
          children: [
            Text(
              role.title,
              style: const TextStyle(fontSize: AppSizes.titleFont),
            ),
            const SizedBox(height: AppSizes.tinyGap),
            Text(role.description),
          ],
        ),
      ),
    );
  }
}
