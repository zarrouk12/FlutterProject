import 'package:google_mlkit_translation/google_mlkit_translation.dart';

/// Wraps Google ML Kit on-device translation.
///
/// Translation models are downloaded on first use (Wi-Fi by default) and then
/// cached locally — subsequent translations work fully offline.
class TranslationService {
  TranslationService();

  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();

  OnDeviceTranslator? _translator;
  String? _activeSource;
  String? _activeTarget;

  /// Map BCP-47 codes used by the app to ML Kit's [TranslateLanguage].
  TranslateLanguage? _toMlKit(String code) {
    switch (code) {
      case 'en':
        return TranslateLanguage.english;
      case 'fr':
        return TranslateLanguage.french;
      case 'ar':
        return TranslateLanguage.arabic;
      default:
        return null;
    }
  }

  /// Whether the model for [code] is already downloaded on the device.
  Future<bool> isModelDownloaded(String code) async {
    final TranslateLanguage? lang = _toMlKit(code);
    if (lang == null) return false;
    return _modelManager.isModelDownloaded(lang.bcpCode);
  }

  /// Ensure the translation model for [code] is available locally.
  /// [requireWifi] defaults to false to allow first-use downloads on cellular.
  Future<void> ensureModel(String code, {bool requireWifi = false}) async {
    final TranslateLanguage? lang = _toMlKit(code);
    if (lang == null) {
      throw ArgumentError('Unsupported language: $code');
    }
    final String mlCode = lang.bcpCode;
    final bool downloaded = await _modelManager.isModelDownloaded(mlCode);
    if (!downloaded) {
      await _modelManager.downloadModel(mlCode, isWifiRequired: requireWifi);
    }
  }

  /// Delete cached model for the given language code (frees disk space).
  Future<void> deleteModel(String code) async {
    final TranslateLanguage? lang = _toMlKit(code);
    if (lang == null) return;
    await _modelManager.deleteModel(lang.bcpCode);
  }

  /// Translate [text] from [source] to [target] (BCP-47 short codes).
  /// Models are downloaded on demand if missing.
  Future<String> translate({
    required String text,
    required String source,
    required String target,
  }) async {
    if (text.trim().isEmpty) return '';
    final TranslateLanguage? src = _toMlKit(source);
    final TranslateLanguage? tgt = _toMlKit(target);
    if (src == null || tgt == null) {
      throw ArgumentError('Unsupported language pair: $source -> $target');
    }

    if (src == tgt) return text;

    // Make sure both models are available.
    await ensureModel(source);
    await ensureModel(target);

    // Reuse existing translator when possible.
    if (_translator == null ||
        _activeSource != source ||
        _activeTarget != target) {
      await _translator?.close();
      _translator = OnDeviceTranslator(
        sourceLanguage: src,
        targetLanguage: tgt,
      );
      _activeSource = source;
      _activeTarget = target;
    }
    return _translator!.translateText(text);
  }

  Future<void> dispose() async {
    await _translator?.close();
    _translator = null;
  }
}
