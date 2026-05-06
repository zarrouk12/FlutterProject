// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'VisionText';

  @override
  String get tagline => 'Scan. Read. Translate. Anywhere.';

  @override
  String get home => 'Home';

  @override
  String get ocr => 'Scan';

  @override
  String get translation => 'Translate';

  @override
  String get history => 'History';

  @override
  String get settings => 'Settings';

  @override
  String get welcomeHeadline => 'Welcome to VisionText';

  @override
  String get welcomeSubtitle =>
      'Powered by on-device Google ML Kit — works fully offline.';

  @override
  String get featureOcrTitle => 'Text Recognition';

  @override
  String get featureOcrDesc =>
      'Extract text from any image or photo using your camera.';

  @override
  String get featureTranslateTitle => 'On-device Translation';

  @override
  String get featureTranslateDesc =>
      'Translate between Arabic, French and English — no internet required.';

  @override
  String get featureHistoryTitle => 'Smart History';

  @override
  String get featureHistoryDesc =>
      'All your scans saved locally, ready to revisit.';

  @override
  String get startScanning => 'Start scanning';

  @override
  String get openTranslator => 'Open translator';

  @override
  String get pickFromGallery => 'Pick from gallery';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get extractedText => 'Extracted text';

  @override
  String get noTextDetected => 'No text detected. Try another image.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Text copied to clipboard';

  @override
  String get translate => 'Translate';

  @override
  String get share => 'Share';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get clear => 'Clear';

  @override
  String get sourceLanguage => 'Source';

  @override
  String get targetLanguage => 'Target';

  @override
  String get originalText => 'Original';

  @override
  String get translatedText => 'Translated';

  @override
  String get enterTextToTranslate => 'Enter or paste text to translate';

  @override
  String get downloadingModel => 'Downloading translation model…';

  @override
  String get modelReady => 'Model ready';

  @override
  String get translating => 'Translating…';

  @override
  String get noHistory => 'No scans yet';

  @override
  String get noHistoryHint => 'Your saved scans will appear here.';

  @override
  String get deleted => 'Deleted';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get clearHistoryConfirm => 'Delete all saved scans?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get arabic => 'Arabic';

  @override
  String get auto => 'Auto';

  @override
  String get permissionDenied => 'Permission denied';

  @override
  String get permissionDeniedHint =>
      'Please grant camera and photo access in system settings.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String scannedOn(String date) {
    return 'Scanned on $date';
  }

  @override
  String characters(int count) {
    return '$count characters';
  }

  @override
  String get about => 'About';

  @override
  String get aboutText =>
      'VisionText uses Google ML Kit for fully on-device text recognition and translation. Your data never leaves your device.';
}
