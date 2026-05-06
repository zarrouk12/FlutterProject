// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'فيجن تكست';

  @override
  String get tagline => 'امسح. اقرأ. ترجم. في أي مكان.';

  @override
  String get home => 'الرئيسية';

  @override
  String get ocr => 'مسح';

  @override
  String get translation => 'ترجمة';

  @override
  String get history => 'السجل';

  @override
  String get settings => 'الإعدادات';

  @override
  String get welcomeHeadline => 'مرحبًا بك في فيجن تكست';

  @override
  String get welcomeSubtitle =>
      'مدعوم بـ Google ML Kit — يعمل بالكامل دون اتصال بالإنترنت.';

  @override
  String get featureOcrTitle => 'التعرّف على النص';

  @override
  String get featureOcrDesc => 'استخرج النص من أي صورة باستخدام كاميرا جهازك.';

  @override
  String get featureTranslateTitle => 'ترجمة بدون إنترنت';

  @override
  String get featureTranslateDesc =>
      'ترجم بين العربية والفرنسية والإنجليزية دون الحاجة للإنترنت.';

  @override
  String get featureHistoryTitle => 'سجل ذكي';

  @override
  String get featureHistoryDesc =>
      'جميع عمليات المسح محفوظة محليًا وجاهزة للمراجعة.';

  @override
  String get startScanning => 'ابدأ المسح';

  @override
  String get openTranslator => 'افتح المترجم';

  @override
  String get pickFromGallery => 'اختر من المعرض';

  @override
  String get takePhoto => 'التقط صورة';

  @override
  String get extractedText => 'النص المستخرج';

  @override
  String get noTextDetected => 'لم يتم اكتشاف نص. جرّب صورة أخرى.';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم نسخ النص';

  @override
  String get translate => 'ترجم';

  @override
  String get share => 'مشاركة';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get clear => 'مسح';

  @override
  String get sourceLanguage => 'المصدر';

  @override
  String get targetLanguage => 'الهدف';

  @override
  String get originalText => 'الأصلي';

  @override
  String get translatedText => 'الترجمة';

  @override
  String get enterTextToTranslate => 'أدخل أو ألصق نصًا للترجمة';

  @override
  String get downloadingModel => 'جارٍ تنزيل نموذج الترجمة…';

  @override
  String get modelReady => 'النموذج جاهز';

  @override
  String get translating => 'جارٍ الترجمة…';

  @override
  String get noHistory => 'لا يوجد سجل بعد';

  @override
  String get noHistoryHint => 'ستظهر عمليات المسح المحفوظة هنا.';

  @override
  String get deleted => 'تم الحذف';

  @override
  String get clearHistory => 'مسح السجل';

  @override
  String get clearHistoryConfirm => 'حذف جميع عمليات المسح المحفوظة؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get appearance => 'المظهر';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get french => 'الفرنسية';

  @override
  String get arabic => 'العربية';

  @override
  String get auto => 'تلقائي';

  @override
  String get permissionDenied => 'تم رفض الإذن';

  @override
  String get permissionDeniedHint =>
      'يرجى السماح بالوصول إلى الكاميرا والصور من الإعدادات.';

  @override
  String get errorGeneric => 'حدث خطأ. يُرجى المحاولة مرة أخرى.';

  @override
  String scannedOn(String date) {
    return 'تم المسح في $date';
  }

  @override
  String characters(int count) {
    return '$count حرفًا';
  }

  @override
  String get about => 'حول التطبيق';

  @override
  String get aboutText =>
      'يستخدم فيجن تكست Google ML Kit للتعرّف على النص وترجمته محليًا بالكامل. بياناتك لا تغادر جهازك أبدًا.';
}
