import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/constants.dart';

/// Notifies listeners when the app's [ThemeMode] changes and persists the
/// selection to [SharedPreferences].
class ThemeNotifier extends ChangeNotifier {
  ThemeNotifier(this._prefs) {
    final String? raw = _prefs.getString(AppConstants.prefsThemeMode);
    _mode = _parse(raw);
  }

  final SharedPreferences _prefs;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _prefs.setString(AppConstants.prefsThemeMode, mode.name);
  }

  Future<void> toggleDark(bool value) =>
      setMode(value ? ThemeMode.dark : ThemeMode.light);

  static ThemeMode _parse(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
