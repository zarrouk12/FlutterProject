import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/constants.dart';
import '../model/scan_result.dart';

/// Persists the scan history list using [SharedPreferences].
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  List<ScanResult> loadHistory() {
    final String? raw = _prefs.getString(AppConstants.prefsHistory);
    if (raw == null || raw.isEmpty) return <ScanResult>[];
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((dynamic e) => ScanResult.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <ScanResult>[];
    }
  }

  Future<void> saveHistory(List<ScanResult> history) async {
    final String raw = jsonEncode(
      history.map((ScanResult e) => e.toMap()).toList(),
    );
    await _prefs.setString(AppConstants.prefsHistory, raw);
  }
}
