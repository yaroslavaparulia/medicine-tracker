import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Налаштування доступності, які зберігаються між запусками.
///
/// [fontScale] — масштаб тексту (1.0, 1.15 або 1.3), [highContrast] —
/// підвищений контраст інтерфейсу. Контролер є [ChangeNotifier], тому
/// зміна налаштувань одразу перемальовує весь застосунок.
class AppSettingsController extends ChangeNotifier {
  AppSettingsController({this.preferences});

  static const double normalFontScale = 1;
  static const double largeFontScale = 1.15;
  static const double extraLargeFontScale = 1.3;

  static const List<double> supportedFontScales = [
    normalFontScale,
    largeFontScale,
    extraLargeFontScale,
  ];

  static const String _fontScaleKey = 'settings.fontScale';
  static const String _highContrastKey = 'settings.highContrast';

  final SharedPreferences? preferences;

  double _fontScale = normalFontScale;
  bool _highContrast = false;

  double get fontScale => _fontScale;
  bool get highContrast => _highContrast;

  Future<void> load() async {
    final prefs = preferences;
    if (prefs == null) return;

    _fontScale = normalizeFontScale(
      prefs.getDouble(_fontScaleKey) ?? normalFontScale,
    );
    _highContrast = prefs.getBool(_highContrastKey) ?? false;
    notifyListeners();
  }

  Future<void> setFontScale(double value) async {
    final normalized = normalizeFontScale(value);
    if (normalized == _fontScale) return;
    _fontScale = normalized;
    notifyListeners();
    await preferences?.setDouble(_fontScaleKey, normalized);
  }

  Future<void> setHighContrast(bool value) async {
    if (value == _highContrast) return;
    _highContrast = value;
    notifyListeners();
    await preferences?.setBool(_highContrastKey, value);
  }

  /// Повертає найближчий підтримуваний масштаб, щоб збережене значення
  /// з попередньої версії не зламало `SegmentedButton`.
  static double normalizeFontScale(double value) {
    var closest = supportedFontScales.first;
    var distance = (value - closest).abs();
    for (final scale in supportedFontScales.skip(1)) {
      final candidate = (value - scale).abs();
      if (candidate < distance) {
        closest = scale;
        distance = candidate;
      }
    }
    return closest;
  }
}
