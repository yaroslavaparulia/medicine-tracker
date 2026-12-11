import 'package:flutter/material.dart';

import '../features/auth/domain/auth_validators.dart';

/// Поле електронної пошти, однакове на екранах реєстрації та входу.
class AuthEmailField extends StatelessWidget {
  const AuthEmailField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      decoration: const InputDecoration(labelText: 'Електронна пошта'),
      validator: AuthValidators.email,
    );
  }
}
