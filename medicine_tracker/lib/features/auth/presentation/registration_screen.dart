import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../domain/auth_validators.dart';
import 'auth_action_state.dart';
import 'login_screen.dart';
import 'role_selection_screen.dart';

/// Екран реєстрації: email, пароль, підтвердження пароля та згода на обробку даних.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key, required this.repository});

  final AuthRepository repository;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen>
    with AuthActionState<RegistrationScreen> {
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
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RoleSelectionScreen(repository: widget.repository),
      ),
    );
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(repository: widget.repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return Scaffold(
      appBar: AppBar(title: const Text('Реєстрація')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(labelText: 'Електронна пошта'),
                  validator: AuthValidators.email,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: const InputDecoration(
                    labelText: 'Пароль',
                    helperText: 'Щонайменше 8 символів',
                  ),
                  validator: AuthValidators.password,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmController,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: const InputDecoration(labelText: 'Повторіть пароль'),
                  validator: (value) => AuthValidators.confirmPassword(
                    value,
                    _passwordController.text,
                  ),
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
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
                ),
                if (_showConsentError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Для реєстрації потрібна згода на обробку даних',
                      style: TextStyle(color: errorColor),
                    ),
                  ),
                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(errorMessage!, style: TextStyle(color: errorColor)),
                  ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Зареєструватися'),
                ),
                const SizedBox(height: 8),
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
