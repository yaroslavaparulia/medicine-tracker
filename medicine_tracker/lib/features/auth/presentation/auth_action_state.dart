import 'package:flutter/widgets.dart';

import '../data/auth_repository.dart';

/// Спільний стан екранів автентифікації: індикатор завантаження та текст помилки.
///
/// Прибирає дублювання коду `try / catch / finally` у кожному екрані.
mixin AuthActionState<T extends StatefulWidget> on State<T> {
  bool isLoading = false;
  String? errorMessage;

  /// Виконує [action], показуючи індикатор завантаження. Якщо дія кинула
  /// [AuthException], текст помилки зберігається в [errorMessage].
  ///
  /// Повертає `true`, якщо дія завершилась успішно.
  Future<bool> runAuthAction(Future<void> Function() action) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      await action();
      return true;
    } on AuthException catch (error) {
      if (mounted) {
        setState(() => errorMessage = error.failure.message);
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
}
