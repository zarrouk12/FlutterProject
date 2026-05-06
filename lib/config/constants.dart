import 'package:flutter/material.dart';

/// Global app-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'VisionText';

  /// SharedPreferences keys.
  static const String prefsThemeMode = 'pref_theme_mode';
  static const String prefsLocale = 'pref_locale';
  static const String prefsHistory = 'pref_scan_history';

  /// UI tokens.
  static const double radiusS = 12;
  static const double radiusM = 16;
  static const double radiusL = 24;
  static const double radiusXL = 32;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 16,
  );

  static const Duration shortAnim = Duration(milliseconds: 220);
  static const Duration mediumAnim = Duration(milliseconds: 380);
  static const Duration longAnim = Duration(milliseconds: 700);

  /// Supported app UI locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];

  /// Supported translation language codes (BCP-47 short codes used by ML Kit).
  static const List<String> translationLanguages = <String>['en', 'fr', 'ar'];
}
