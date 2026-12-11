import 'package:flutter/material.dart';

import '../core/app_sizes.dart';

/// Червоний текст помилки під полями форми. Якщо [message] дорівнює `null`,
/// нічого не показує (замінює однакові блоки `if (...) Padding(Text(...))` у екранах).
class AuthErrorText extends StatelessWidget {
  const AuthErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.smallGap),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
