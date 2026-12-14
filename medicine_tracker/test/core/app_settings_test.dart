import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/core/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppSettingsController', () {
    test('без SharedPreferences працює лише в пам’яті', () async {
      final controller = AppSettingsController();
      await controller.load();
      expect(controller.fontScale, AppSettingsController.normalFontScale);
      expect(controller.highContrast, isFalse);

      await controller.setFontScale(AppSettingsController.extraLargeFontScale);
      expect(controller.fontScale, AppSettingsController.extraLargeFontScale);

      await controller.setHighContrast(true);
      expect(controller.highContrast, isTrue);
    });

    test('load відновлює збережені налаштування', () async {
      SharedPreferences.setMockInitialValues({
        'settings.fontScale': 1.3,
        'settings.highContrast': true,
      });
      final preferences = await SharedPreferences.getInstance();
      final controller = AppSettingsController(preferences: preferences);

      await controller.load();

      expect(controller.fontScale, AppSettingsController.extraLargeFontScale);
      expect(controller.highContrast, isTrue);
    });

    test('set зберігає значення у SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final controller = AppSettingsController(preferences: preferences);

      await controller.setFontScale(AppSettingsController.largeFontScale);
      await controller.setHighContrast(true);

      expect(preferences.getDouble('settings.fontScale'), 1.15);
      expect(preferences.getBool('settings.highContrast'), isTrue);
    });

    test('set не повідомляє про зміну, якщо значення те саме', () async {
      final controller = AppSettingsController();
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.setFontScale(AppSettingsController.normalFontScale);
      await controller.setHighContrast(false);

      expect(notifications, 0);
    });

    test('normalizeFontScale обирає найближчий підтримуваний масштаб', () {
      expect(AppSettingsController.normalizeFontScale(0.5), 1);
      expect(AppSettingsController.normalizeFontScale(1.1), 1.15);
      expect(AppSettingsController.normalizeFontScale(1.2), 1.15);
      expect(AppSettingsController.normalizeFontScale(1.25), 1.3);
      expect(AppSettingsController.normalizeFontScale(2), 1.3);
    });
  });
}
