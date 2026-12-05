import 'package:flutter/material.dart';

import '../../home/home_placeholder.dart';
import '../data/auth_repository.dart';
import '../domain/auth_validators.dart';
import '../domain/user_role.dart';
import 'auth_action_state.dart';
import 'registration_screen.dart';
import 'role_selection_screen.dart';

/// Екран входу з посиланням на відновлення пароля та реєстрацію.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.repository});

  final AuthRepository repository;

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
    final Widget next = selectedRole == null
        ? RoleSelectionScreen(repository: widget.repository)
        : HomePlaceholder(role: selectedRole, repository: widget.repository);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => next),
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
        content: Text('Якщо акаунт існує, на цю адресу надіслано лист із посиланням'),
      ),
    );
  }

  void _openRegistration() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RegistrationScreen(repository: widget.repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вхід')),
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
                ),
                const SizedBox(height: 16),
                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      errorMessage!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                FilledButton(
                  onPressed: isLoading ? null : _signIn,
                  child: isLoading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Увійти'),
                ),
                const SizedBox(height: 8),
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
