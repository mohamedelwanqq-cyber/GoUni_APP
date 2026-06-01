import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../settings/app_settings_store.dart';

/// Global theme + localization toggle.
class AppNotifier extends ChangeNotifier {
  bool _isDark = true;
  /// Default UI language is English.
  bool _isArabic = false;
  bool _loaded = false;

  bool get isDark => _isDark;
  bool get isArabic => _isArabic;
  bool get isLoaded => _loaded;

  TextDirection get textDirection =>
      _isArabic ? TextDirection.rtl : TextDirection.ltr;

  /// Aligns with reading direction (right in Arabic, left in English).
  TextAlign get textAlign => TextAlign.start;

  CrossAxisAlignment get columnAlign => CrossAxisAlignment.start;

  Future<void> loadFromStorage() async {
    final saved = await AppSettingsStore.load();
    _isDark = saved.isDark;
    _isArabic = saved.isArabic;
    _loaded = true;
    notifyListeners();
  }

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
    AppSettingsStore.saveDark(_isDark);
  }

  void toggleLang() {
    _isArabic = !_isArabic;
    notifyListeners();
    AppSettingsStore.saveArabic(_isArabic);
  }

  String t(String ar, String en) => _isArabic ? ar : en;

  Color get bg => _isDark ? kDarkBg : kGray;
  Color get card => _isDark ? kDarkCard : Colors.white;
  Color get border => _isDark ? kDarkBorder : const Color(0xFFE0E0E0);
  Color get text => _isDark ? kTextPrimary : kNavy;
  Color get subText => _isDark ? kTextSecondary : const Color(0xFF6B7280);
}

final app = AppNotifier();
