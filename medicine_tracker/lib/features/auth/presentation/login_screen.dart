import 'package:flutter/material.dart';

import '../../../core/app_settings.dart';
import '../../../core/app_sizes.dart';
import '../../../core/navigation.dart';
import '../../../widgets/auth_email_field.dart';
import '../../../widgets/auth_error_text.dart';
import '../../../widgets/loading_filled_button.dart';
import '../../family/data/family_invite_service.dart';
import '../../health/data/health_repository.dart';
import '../../home/home_placeholder.dart';
import '../data/auth_repository.dart';
import '../data/demo_auth_repository.dart';
import '../domain/auth_validators.dart';
import '../domain/user_role.dart';
import 'auth_action_state.dart';
import 'registration_screen.dart';
import 'role_selection_screen.dart';

/// Екран входу з посиланням на відновлення пароля та реєстрацію.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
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
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with AuthActionState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    UserRole? role;
    final success = await runAuthAction(() async {
      await widget.repository.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      role = await widget.repository.fetchRole();
    });
    if (!success || !mounted) return;

    final selectedRole = role;
    replaceScreen(
      context,
      selectedRole == null
          ? RoleSelectionScreen(
              repository: widget.repository,
              healthRepository: widget.healthRepository,
              settingsController: widget.settingsController,
              inviteService: widget.inviteService,
            )
          : HomePlaceholder(
              role: selectedRole,
              repository: widget.repository,
              healthRepository: widget.healthRepository,
              settingsController: widget.settingsController,
              inviteService: widget.inviteService,
            ),
    );
  }

  Future<void> _resetPassword() async {
    final emailError = AuthValidators.email(_emailController.text);
    if (emailError != null) {
      setState(() => errorMessage = emailError);
      return;
    }

    final success = await runAuthAction(() async {
      try {
        await widget.repository.sendPasswordReset(_emailController.text);
      } on AuthException catch (error) {
        // Не розкриваємо, чи існує акаунт з такою адресою.
        if (error.failure != AuthFailure.wrongCredentials) {
          rethrow;
        }
      }
    });
    if (success) {
      _showResetConfirmation();
    }
  }

  void _showResetConfirmation() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Якщо акаунт існує, на цю адресу надіслано лист із посиланням',
        ),
      ),
    );
  }

  void _openRegistration() {
    replaceScreen(
      context,
      RegistrationScreen(
        repository: widget.repository,
        healthRepository: widget.healthRepository,
        settingsController: widget.settingsController,
        inviteService: widget.inviteService,
      ),
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: true,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      onFieldSubmitted: (_) {
        if (!isLoading) {
          _signIn();
        }
      },
      decoration: const InputDecoration(labelText: 'Пароль'),
      validator: (value) =>
          (value == null || value.isEmpty) ? 'Введіть пароль' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вхід')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.repository is DemoAuthRepository) ...[
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppSizes.fieldGap),
                      child: Text(
                        'Демо-режим без Firebase. Увійдіть з будь-якою '
                        'коректною поштою та паролем, потім оберіть роль.',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.fieldGap),
                ],
                AuthEmailField(controller: _emailController),
                const SizedBox(height: AppSizes.fieldGap),
                _passwordField(),
                const SizedBox(height: AppSizes.fieldGap),
                AuthErrorText(errorMessage),
                LoadingFilledButton(
                  label: 'Увійти',
                  isLoading: isLoading,
                  onPressed: _signIn,
                ),
                const SizedBox(height: AppSizes.smallGap),
                TextButton(
                  onPressed: isLoading ? null : _resetPassword,
                  child: const Text('Забули пароль?'),
                ),
                TextButton(
                  onPressed: isLoading ? null : _openRegistration,
                  child: const Text('Створити акаунт'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
