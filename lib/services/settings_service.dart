import 'package:hive_flutter/hive_flutter.dart';

/// خدمة الإعدادات
class SettingsService {
  static const String _settingsBox = 'settings_box';
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language';
  
  static Box? _box;

  /// تهيئة الإعدادات
  static Future<void> init() async {
    _box = await Hive.openBox(_settingsBox);
  }

  /// الحصول على Box
  static Box get box {
    if (_box == null) {
      throw Exception('Settings not initialized. Call init() first.');
    }
    return _box!;
  }

  /// حفظ الثيم
  static Future<void> setThemeMode(bool isDark) async {
    await box.put(_themeKey, isDark);
  }

  /// الحصول على الثيم
  static bool getThemeMode() {
    return box.get(_themeKey, defaultValue: false) as bool;
  }

  /// حفظ اللغة
  static Future<void> setLanguage(String languageCode) async {
    await box.put(_languageKey, languageCode);
  }

  /// الحصول على اللغة
  static String getLanguage() {
    return box.get(_languageKey, defaultValue: 'ar') as String;
  }

  /// Stream للثيم
  static Stream<bool> watchThemeMode() {
    return box.watch(key: _themeKey).map((event) {
      return event.value as bool? ?? false;
    });
  }

  /// Stream للغة
  static Stream<String> watchLanguage() {
    return box.watch(key: _languageKey).map((event) {
      return event.value as String? ?? 'ar';
    });
  }
}
