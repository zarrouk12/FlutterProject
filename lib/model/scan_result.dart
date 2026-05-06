import 'dart:convert';

/// A single OCR scan result persisted to local storage.
class ScanResult {
  ScanResult({
    required this.id,
    required this.text,
    required this.createdAt,
    this.detectedLanguage,
    this.imagePath,
    this.translation,
    this.translationLanguage,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final String? detectedLanguage;
  final String? imagePath;
  final String? translation;
  final String? translationLanguage;

  ScanResult copyWith({
    String? text,
    String? detectedLanguage,
    String? imagePath,
    String? translation,
    String? translationLanguage,
  }) => ScanResult(
    id: id,
    createdAt: createdAt,
    text: text ?? this.text,
    detectedLanguage: detectedLanguage ?? this.detectedLanguage,
    imagePath: imagePath ?? this.imagePath,
    translation: translation ?? this.translation,
    translationLanguage: translationLanguage ?? this.translationLanguage,
  );

  /// Short preview used in list views.
  String get preview {
    final String trimmed = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.length <= 90) return trimmed;
    return '${trimmed.substring(0, 90)}…';
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'detectedLanguage': detectedLanguage,
    'imagePath': imagePath,
    'translation': translation,
    'translationLanguage': translationLanguage,
  };

  factory ScanResult.fromMap(Map<String, dynamic> map) => ScanResult(
    id: map['id'] as String,
    text: map['text'] as String? ?? '',
    createdAt:
        DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    detectedLanguage: map['detectedLanguage'] as String?,
    imagePath: map['imagePath'] as String?,
    translation: map['translation'] as String?,
    translationLanguage: map['translationLanguage'] as String?,
  );

  String toJson() => jsonEncode(toMap());

  factory ScanResult.fromJson(String source) =>
      ScanResult.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
