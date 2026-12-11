/// Розміри, відступи та шрифти, спільні для екранів застосунку.
///
/// Іменовані константи замінюють «магічні числа» в коді інтерфейсу.
class AppSizes {
  const AppSizes._();

  /// Мінімальний розмір основного тексту (нефункціональна вимога: ≥ 18 sp).
  static const double bodyFont = 18;

  /// Розмір заголовка на кнопках вибору ролі.
  static const double titleFont = 20;

  /// Мінімальна висота кнопки (нефункціональна вимога: ≥ 48 dp).
  static const double buttonHeight = 56;

  static const double screenPadding = 24;
  static const double fieldGap = 16;
  static const double smallGap = 8;
  static const double tinyGap = 4;
  static const double roleButtonPadding = 12;

  static const double spinnerSize = 24;
  static const double spinnerStroke = 2;
}
