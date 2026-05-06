// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'VisionText';

  @override
  String get tagline => 'Scannez. Lisez. Traduisez. Partout.';

  @override
  String get home => 'Accueil';

  @override
  String get ocr => 'Scanner';

  @override
  String get translation => 'Traduire';

  @override
  String get history => 'Historique';

  @override
  String get settings => 'Paramètres';

  @override
  String get welcomeHeadline => 'Bienvenue sur VisionText';

  @override
  String get welcomeSubtitle =>
      'Propulsé par Google ML Kit — fonctionne entièrement hors ligne.';

  @override
  String get featureOcrTitle => 'Reconnaissance de texte';

  @override
  String get featureOcrDesc =>
      'Extrayez du texte de n\'importe quelle image ou photo avec votre appareil.';

  @override
  String get featureTranslateTitle => 'Traduction hors ligne';

  @override
  String get featureTranslateDesc =>
      'Traduisez entre l\'arabe, le français et l\'anglais — sans connexion.';

  @override
  String get featureHistoryTitle => 'Historique intelligent';

  @override
  String get featureHistoryDesc =>
      'Tous vos scans enregistrés localement, prêts à être consultés.';

  @override
  String get startScanning => 'Commencer à scanner';

  @override
  String get openTranslator => 'Ouvrir le traducteur';

  @override
  String get pickFromGallery => 'Choisir dans la galerie';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get extractedText => 'Texte extrait';

  @override
  String get noTextDetected => 'Aucun texte détecté. Essayez une autre image.';

  @override
  String get copy => 'Copier';

  @override
  String get copied => 'Texte copié dans le presse-papiers';

  @override
  String get translate => 'Traduire';

  @override
  String get share => 'Partager';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get clear => 'Effacer';

  @override
  String get sourceLanguage => 'Source';

  @override
  String get targetLanguage => 'Cible';

  @override
  String get originalText => 'Original';

  @override
  String get translatedText => 'Traduction';

  @override
  String get enterTextToTranslate => 'Saisissez ou collez du texte à traduire';

  @override
  String get downloadingModel => 'Téléchargement du modèle…';

  @override
  String get modelReady => 'Modèle prêt';

  @override
  String get translating => 'Traduction en cours…';

  @override
  String get noHistory => 'Aucun scan';

  @override
  String get noHistoryHint => 'Vos scans enregistrés apparaîtront ici.';

  @override
  String get deleted => 'Supprimé';

  @override
  String get clearHistory => 'Effacer l\'historique';

  @override
  String get clearHistoryConfirm => 'Supprimer tous les scans enregistrés ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get appearance => 'Apparence';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get language => 'Langue';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'Arabe';

  @override
  String get auto => 'Auto';

  @override
  String get permissionDenied => 'Permission refusée';

  @override
  String get permissionDeniedHint =>
      'Veuillez autoriser l\'accès à la caméra et aux photos.';

  @override
  String get errorGeneric => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String scannedOn(String date) {
    return 'Scanné le $date';
  }

  @override
  String characters(int count) {
    return '$count caractères';
  }

  @override
  String get about => 'À propos';

  @override
  String get aboutText =>
      'VisionText utilise Google ML Kit pour la reconnaissance et la traduction de texte entièrement sur l\'appareil. Vos données ne quittent jamais votre téléphone.';
}
