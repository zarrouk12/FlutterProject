import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../config/constants.dart';
import '../l10n/app_localizations.dart';
import '../model/scan_result.dart';
import '../notifier/scan_notifier.dart';
import '../services/translation_service.dart';
import '../utils/formatters.dart';

/// On-device translation page using Google ML Kit Translation.
class TranslationPage extends StatefulWidget {
  const TranslationPage({super.key});

  @override
  State<TranslationPage> createState() => _TranslationPageState();
}

class _TranslationPageState extends State<TranslationPage> {
  final TranslationService _service = TranslationService();
  final TextEditingController _controller = TextEditingController();

  String _source = 'en';
  String _target = 'fr';
  String _result = '';
  bool _busy = false;
  String? _statusMsg;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScanResult? current = context.read<ScanNotifier>().current;
    if (current != null && _controller.text.isEmpty) {
      _controller.text = current.text;
      final String? det = current.detectedLanguage;
      if (det != null && AppConstants.translationLanguages.contains(det)) {
        _source = det;
        if (_target == _source) {
          _target = AppConstants.translationLanguages.firstWhere(
            (String e) => e != _source,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _service.dispose();
    super.dispose();
  }

  Future<void> _translate() async {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    final AppLocalizations t = AppLocalizations.of(context);

    setState(() {
      _busy = true;
      _result = '';
      _statusMsg = t.downloadingModel;
    });

    try {
      // Pre-check models so we can show a friendlier status message.
      final bool srcReady = await _service.isModelDownloaded(_source);
      final bool tgtReady = await _service.isModelDownloaded(_target);
      if (srcReady && tgtReady && mounted) {
        setState(() => _statusMsg = t.translating);
      }

      final String out = await _service.translate(
        text: text,
        source: _source,
        target: _target,
      );
      if (!mounted) return;
      setState(() {
        _result = out;
        _busy = false;
        _statusMsg = null;
      });

      // Persist translation back to the current scan result, if any.
      final ScanNotifier scan = context.read<ScanNotifier>();
      final ScanResult? current = scan.current;
      if (current != null && current.text == text) {
        await scan.save(
          current.copyWith(translation: out, translationLanguage: _target),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMsg = null;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.errorGeneric)));
    }
  }

  void _swap() {
    setState(() {
      final String s = _source;
      _source = _target;
      _target = s;
      // Optionally swap displayed result with input.
      if (_result.isNotEmpty) {
        final String oldInput = _controller.text;
        _controller.text = _result;
        _result = oldInput;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final AppLocalizations t = AppLocalizations.of(context);

    return SafeArea(
      child: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(pinned: true, title: Text(t.translation)),
          SliverPadding(
            padding: AppConstants.pagePadding,
            sliver: SliverList.list(
              children: <Widget>[
                _LangSelector(
                  source: _source,
                  target: _target,
                  onSourceChanged: (String c) => setState(() {
                    _source = c;
                    if (_target == _source) {
                      _target = AppConstants.translationLanguages.firstWhere(
                        (String e) => e != _source,
                      );
                    }
                  }),
                  onTargetChanged: (String c) => setState(() {
                    _target = c;
                    if (_target == _source) {
                      _source = AppConstants.translationLanguages.firstWhere(
                        (String e) => e != _target,
                      );
                    }
                  }),
                  onSwap: _swap,
                ),
                const SizedBox(height: 18),
                Text(
                  t.originalText,
                  style: tt.titleSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(hintText: t.enterTextToTranslate),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: (_busy || _controller.text.trim().isEmpty)
                      ? null
                      : _translate,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.translate_rounded),
                  label: Text(
                    _busy ? (_statusMsg ?? t.translating) : t.translate,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  t.translatedText,
                  style: tt.titleSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                _ResultCard(
                  text: _result,
                  empty: _result.isEmpty,
                  onCopy: _result.isEmpty
                      ? null
                      : () {
                          Clipboard.setData(ClipboardData(text: _result));
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(t.copied)));
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LangSelector extends StatelessWidget {
  const _LangSelector({
    required this.source,
    required this.target,
    required this.onSourceChanged,
    required this.onTargetChanged,
    required this.onSwap,
  });

  final String source;
  final String target;
  final ValueChanged<String> onSourceChanged;
  final ValueChanged<String> onTargetChanged;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _LangDropdown(value: source, onChanged: onSourceChanged),
          ),
          IconButton(
            tooltip: 'Swap',
            onPressed: onSwap,
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
          Expanded(
            child: _LangDropdown(value: target, onChanged: onTargetChanged),
          ),
        ],
      ),
    );
  }
}

class _LangDropdown extends StatelessWidget {
  const _LangDropdown({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        onChanged: (String? v) {
          if (v != null) onChanged(v);
        },
        items: AppConstants.translationLanguages
            .map(
              (String code) => DropdownMenuItem<String>(
                value: code,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: <Widget>[
                      Text(
                        Formatters.languageFlag(code),
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          Formatters.languageName(code),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.text,
    required this.empty,
    required this.onCopy,
  });

  final String text;
  final bool empty;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 120),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            cs.primary.withValues(alpha: .08),
            cs.secondary.withValues(alpha: .08),
          ],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .4)),
      ),
      child: empty
          ? Center(
              child: Text(
                '—',
                style: tt.headlineSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SelectableText(
                  text,
                  style: tt.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(AppLocalizations.of(context).copy),
                  ),
                ),
              ],
            ),
    );
  }
}
