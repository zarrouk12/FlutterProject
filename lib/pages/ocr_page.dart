import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../config/constants.dart';
import '../l10n/app_localizations.dart';
import '../menu/main_scaffold.dart';
import '../model/scan_result.dart';
import '../notifier/scan_notifier.dart';
import '../services/ocr_service.dart';
import '../utils/formatters.dart';

/// OCR page: pick image, run ML Kit text recognition, view & save result.
class OcrPage extends StatefulWidget {
  const OcrPage({super.key});

  @override
  State<OcrPage> createState() => _OcrPageState();
}

class _OcrPageState extends State<OcrPage> {
  final ImagePicker _picker = ImagePicker();
  final OcrService _ocr = OcrService();

  File? _image;
  String? _text;
  String? _detectedLang;
  bool _busy = false;

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }

  Future<bool> _ensurePermission(ImageSource source) async {
    Permission p;
    if (source == ImageSource.camera) {
      p = Permission.camera;
    } else {
      // image_picker handles gallery permission internally on modern Android
      // (Photo Picker), so we don't need to request anything.
      return true;
    }
    final PermissionStatus status = await p.request();
    return status.isGranted || status.isLimited;
  }

  Future<void> _pick(ImageSource source) async {
    final AppLocalizations t = AppLocalizations.of(context);
    try {
      final bool ok = await _ensurePermission(source);
      if (!ok) {
        if (!mounted) return;
        context.showSnack('${t.permissionDenied}. ${t.permissionDeniedHint}');
        return;
      }

      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 2400,
        imageQuality: 90,
      );
      if (file == null) return;

      setState(() {
        _image = File(file.path);
        _text = null;
        _detectedLang = null;
        _busy = true;
      });

      final String text = await _ocr.extractText(file.path);
      final String? lang = text.isEmpty
          ? null
          : await _ocr.identifyLanguage(text);

      if (!mounted) return;
      setState(() {
        _text = text;
        _detectedLang = lang;
        _busy = false;
      });

      // Auto-save non-empty results.
      if (text.isNotEmpty) {
        final ScanResult result = ScanResult(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: text,
          createdAt: DateTime.now(),
          detectedLanguage: lang,
          imagePath: file.path,
        );
        await context.read<ScanNotifier>().save(result);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.showSnack(t.errorGeneric);
    }
  }

  void _copy() {
    final String? text = _text;
    if (text == null || text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    context.showSnack(AppLocalizations.of(context).copied);
  }

  void _translate() {
    final String? text = _text;
    if (text == null || text.isEmpty) return;
    final ScanNotifier scan = context.read<ScanNotifier>();
    final ScanResult result =
        scan.current ??
        ScanResult(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: text,
          createdAt: DateTime.now(),
          detectedLanguage: _detectedLang,
          imagePath: _image?.path,
        );
    scan.setCurrent(result);
    MainScaffold.goTo(context, 2);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final AppLocalizations t = AppLocalizations.of(context);

    return SafeArea(
      child: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(pinned: true, title: Text(t.ocr)),
          SliverPadding(
            padding: AppConstants.pagePadding,
            sliver: SliverList.list(
              children: <Widget>[
                _ImagePreview(image: _image, busy: _busy),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _pick(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(t.pickFromGallery),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _busy
                            ? null
                            : () => _pick(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(t.takePhoto),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (_text != null) ...<Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        t.extractedText,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_detectedLang != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primary.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${Formatters.languageFlag(_detectedLang!)} ${_detectedLang!.toUpperCase()}',
                            style: tt.labelMedium?.copyWith(color: cs.primary),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _TextResultCard(text: _text!),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _text!.isEmpty ? null : _copy,
                          icon: const Icon(Icons.copy_rounded),
                          label: Text(t.copy),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _text!.isEmpty ? null : _translate,
                          icon: const Icon(Icons.translate_rounded),
                          label: Text(t.translate),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.image, required this.busy});
  final File? image;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 16 / 11,
      child: AnimatedContainer(
        duration: AppConstants.shortAnim,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          image: image == null
              ? null
              : DecorationImage(image: FileImage(image!), fit: BoxFit.cover),
        ),
        child: image == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.image_search_rounded,
                      size: 56,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pick an image to extract text',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              )
            : (busy
                  ? Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: .35),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusL,
                        ),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    )
                  : null),
      ),
    );
  }
}

class _TextResultCard extends StatelessWidget {
  const _TextResultCard({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final AppLocalizations t = AppLocalizations.of(context);
    final bool empty = text.isEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .4)),
      ),
      child: empty
          ? Row(
              children: <Widget>[
                Icon(Icons.search_off_rounded, color: cs.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t.noTextDetected,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            )
          : SelectableText(text, style: tt.bodyLarge?.copyWith(height: 1.5)),
    );
  }
}
