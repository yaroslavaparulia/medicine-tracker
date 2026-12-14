import 'package:flutter/material.dart';

import '../core/app_sizes.dart';

/// Основна кнопка форми: під час виконання дії показує індикатор завантаження
/// і блокується, щоб запобігти повторним натисканням.
class LoadingFilledButton extends StatelessWidget {
  const LoadingFilledButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              height: AppSizes.spinnerSize,
              width: AppSizes.spinnerSize,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.spinnerStroke,
              ),
            )
          : Text(label),
    );
  }
}
