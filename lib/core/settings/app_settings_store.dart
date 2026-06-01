import 'package:shared_preferences/shared_preferences.dart';

/// Persists theme and language across app restarts.
class AppSettingsStore {
  AppSettingsStore._();

  static const _keyDark = 'settings_is_dark';
  static const _keyArabic = 'settings_is_arabic';

  static Future<({bool isDark, bool isArabic})> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      isDark: prefs.getBool(_keyDark) ?? true,
      isArabic: prefs.getBool(_keyArabic) ?? false,
    );
  }

  static Future<void> saveDark(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDark, isDark);
  }

  static Future<void> saveArabic(bool isArabic) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyArabic, isArabic);
  }
}
