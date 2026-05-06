import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// String / date formatting helpers.
class Formatters {
  Formatters._();

  static String date(DateTime dt, [String? localeCode]) {
    final DateFormat fmt = DateFormat.yMMMd(localeCode).add_Hm();
    return fmt.format(dt);
  }

  /// Pretty name for a translation language code.
  static String languageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'fr':
        return 'Français';
      case 'ar':
        return 'العربية';
      default:
        return code.toUpperCase();
    }
  }

  static String languageFlag(String code) {
    switch (code) {
      case 'en':
        return '🇬🇧';
      case 'fr':
        return '🇫🇷';
      case 'ar':
        return '🇸🇦';
      default:
        return '🌐';
    }
  }
}

/// Convenience BuildContext extension.
extension SnackContext on BuildContext {
  void showSnack(String msg) {
    final ScaffoldMessengerState m = ScaffoldMessenger.of(this);
    m
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }
}
