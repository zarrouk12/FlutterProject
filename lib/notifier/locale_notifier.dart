import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/constants.dart';

/// Holds the user-selected app UI [Locale] (or null = system).
class LocaleNotifier extends ChangeNotifier {
  LocaleNotifier(this._prefs) {
    final String? code = _prefs.getString(AppConstants.prefsLocale);
    if (code != null && code.isNotEmpty) {
      _locale = Locale(code);
    }
  }

  final SharedPreferences _prefs;
  Locale? _locale;

  /// `null` means "follow system".
  Locale? get locale => _locale;

  /// Locale code or 'auto'.
  String get codeOrAuto => _locale?.languageCode ?? 'auto';

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    notifyListeners();
    if (locale == null) {
      await _prefs.remove(AppConstants.prefsLocale);
    } else {
      await _prefs.setString(AppConstants.prefsLocale, locale.languageCode);
    }
  }

  Future<void> setByCode(String code) async {
    if (code == 'auto') {
      await setLocale(null);
    } else {
      await setLocale(Locale(code));
    }
  }
}
