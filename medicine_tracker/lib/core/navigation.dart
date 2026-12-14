import 'package:flutter/material.dart';

/// Замінює поточний екран новим: користувач не може повернутися кнопкою «Назад».
void replaceScreen(BuildContext context, Widget screen) {
  Navigator.of(
    context,
  ).pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));
}
