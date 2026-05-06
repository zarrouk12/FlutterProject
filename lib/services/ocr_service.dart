import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Wraps Google ML Kit on-device text recognition + language identification.
class OcrService {
  OcrService();

  /// Lazy-initialized recognizers per script. Latin handles English/French.
  final TextRecognizer _latin = TextRecognizer(
    script: TextRecognitionScript.latin,
  );
  final LanguageIdentifier _langId = LanguageIdentifier(
    confidenceThreshold: 0.5,
  );

  /// Run OCR on the image at [imagePath]. Returns the raw extracted text
  /// (may be empty when no text is found).
  Future<String> extractText(String imagePath) async {
    final InputImage image = InputImage.fromFilePath(imagePath);
    final RecognizedText result = await _latin.processImage(image);
    return result.text.trim();
  }

  /// Identify dominant language code (BCP-47) for [text].
  /// Returns `null` when undetermined.
  Future<String?> identifyLanguage(String text) async {
    if (text.trim().isEmpty) return null;
    try {
      final String code = await _langId.identifyLanguage(text);
      if (code == 'und') return null;
      // ML Kit may return things like 'en-Latn'; keep the first part.
      return code.split('-').first;
    } catch (_) {
      return null;
    }
  }

  Future<void> dispose() async {
    await _latin.close();
    await _langId.close();
  }
}
