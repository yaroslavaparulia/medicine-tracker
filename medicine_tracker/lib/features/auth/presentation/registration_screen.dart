import 'package:flutter/material.dart';

import '../../../core/app_settings.dart';
import '../../../core/app_sizes.dart';
import '../../../core/navigation.dart';
import '../../../widgets/auth_email_field.dart';
import '../../../widgets/auth_error_text.dart';
import '../../../widgets/loading_filled_button.dart';
import '../../family/data/family_invite_service.dart';
import '../../health/data/health_repository.dart';
import '../data/auth_repository.dart';
import '../domain/auth_validators.dart';
import 'auth_action_state.dart';
import 'login_screen.dart';
import 'role_selection_screen.dart';

/// Екран реєстрації: email, пароль, підтвердження пароля та згода на обробку даних.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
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
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen>
    with AuthActionState<RegistrationScreen> {
  static const String _consentRequiredMessage =
      'Для реєстрації потрібна згода на обробку даних';

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _consent = false;
  bool _showConsentError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    setState(() => _showConsentError = !_consent);
    if (!formIsValid || !_consent) {
      return;
    }

    final success = await runAuthAction(
      () => widget.repository.register(
        email: _emailController.text,
        password: _passwordController.text,
        consentAccepted: _consent,
      ),
    );
    if (!success || !mounted) return;
    replaceScreen(
      context,
      RoleSelectionScreen(
        repository: widget.repository,
        healthRepository: widget.healthRepository,
        settingsController: widget.settingsController,
        inviteService: widget.inviteService,
      ),
    );
  }

  void _openLogin() {
    replaceScreen(
      context,
      LoginScreen(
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
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.newPassword],
      decoration: const InputDecoration(
        labelText: 'Пароль',
        helperText: 'Щонайменше ${AuthValidators.minPasswordLength} символів',
      ),
      validator: AuthValidators.password,
    );
  }

  Widget _confirmField() {
    return TextFormField(
      controller: _confirmController,
      obscureText: true,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.newPassword],
      decoration: const InputDecoration(labelText: 'Повторіть пароль'),
      validator: (value) =>
          AuthValidators.confirmPassword(value, _passwordController.text),
    );
  }

  Widget _consentCheckbox() {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: _consent,
      onChanged: (value) => setState(() {
        _consent = value ?? false;
        _showConsentError = false;
      }),
      title: const Text(
        'Я погоджуюсь на обробку моїх персональних даних, '
        'зокрема даних про стан здоров’я',
      ),
    );
  }

  Widget _consentError() {
    return AuthErrorText(_showConsentError ? _consentRequiredMessage : null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Реєстрація')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthEmailField(controller: _emailController),
                const SizedBox(height: AppSizes.fieldGap),
                _passwordField(),
                const SizedBox(height: AppSizes.fieldGap),
                _confirmField(),
                const SizedBox(height: AppSizes.fieldGap),
                _consentCheckbox(),
                _consentError(),
                AuthErrorText(errorMessage),
                const SizedBox(height: AppSizes.smallGap),
                LoadingFilledButton(
                  label: 'Зареєструватися',
                  isLoading: isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSizes.smallGap),
                TextButton(
                  onPressed: isLoading ? null : _openLogin,
                  child: const Text('Уже є акаунт? Увійти'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
