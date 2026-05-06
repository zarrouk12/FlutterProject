import 'package:flutter/foundation.dart';

import '../model/scan_result.dart';
import '../services/storage_service.dart';

/// Manages the in-memory list of scan results and persists changes via
/// [StorageService].
class ScanNotifier extends ChangeNotifier {
  ScanNotifier(this._storage) {
    _history = _storage.loadHistory();
  }

  final StorageService _storage;

  late List<ScanResult> _history;
  ScanResult? _current;

  List<ScanResult> get history => List<ScanResult>.unmodifiable(_history);
  ScanResult? get current => _current;

  void setCurrent(ScanResult? result) {
    _current = result;
    notifyListeners();
  }

  Future<void> save(ScanResult result) async {
    // Replace if same id, otherwise prepend.
    final int existing = _history.indexWhere(
      (ScanResult e) => e.id == result.id,
    );
    if (existing >= 0) {
      _history[existing] = result;
    } else {
      _history.insert(0, result);
    }
    _current = result;
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> remove(String id) async {
    _history.removeWhere((ScanResult e) => e.id == id);
    if (_current?.id == id) _current = null;
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> clear() async {
    _history = <ScanResult>[];
    _current = null;
    notifyListeners();
    await _storage.saveHistory(_history);
  }
}
