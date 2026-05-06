import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../config/constants.dart';
import '../l10n/app_localizations.dart';
import '../menu/main_scaffold.dart';
import '../model/scan_result.dart';
import '../notifier/locale_notifier.dart';
import '../notifier/scan_notifier.dart';
import '../utils/formatters.dart';

/// Lists all saved [ScanResult]s with swipe-to-delete and a detail dialog.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ScanNotifier scan = context.watch<ScanNotifier>();
    final List<ScanResult> items = scan.history;
    final String localeCode =
        context.watch<LocaleNotifier>().locale?.languageCode ??
        Localizations.localeOf(context).languageCode;

    return SafeArea(
      child: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            title: Text(t.history),
            actions: <Widget>[
              if (items.isNotEmpty)
                IconButton(
                  tooltip: t.clearHistory,
                  onPressed: () => _confirmClear(context),
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          if (items.isEmpty)
            SliverFillRemaining(hasScrollBody: false, child: _Empty(t: t))
          else
            SliverPadding(
              padding: AppConstants.pagePadding,
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (BuildContext _, int i) {
                  final ScanResult r = items[i];
                  return _HistoryTile(
                    result: r,
                    localeCode: localeCode,
                    onDelete: () => context.read<ScanNotifier>().remove(r.id),
                    onTap: () => _openDetail(context, r),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final AppLocalizations t = AppLocalizations.of(context);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(t.clearHistory),
        content: Text(t.clearHistoryConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(t.confirm),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<ScanNotifier>().clear();
    }
  }

  void _openDetail(BuildContext context, ScanResult r) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext c) => _DetailSheet(result: r),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.result,
    required this.localeCode,
    required this.onDelete,
    required this.onTap,
  });

  final ScanResult result;
  final String localeCode;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final AppLocalizations t = AppLocalizations.of(context);

    return Dismissible(
      key: ValueKey<String>(result.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 24),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
        ),
        child: Icon(Icons.delete, color: cs.onErrorContainer),
      ),
      onDismissed: (_) {
        onDelete();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.deleted)));
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppConstants.radiusL),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.text_snippet_outlined, color: cs.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        result.preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          Text(
                            t.scannedOn(
                              Formatters.date(result.createdAt, localeCode),
                            ),
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          if (result.detectedLanguage != null) ...<Widget>[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: cs.secondary.withValues(alpha: .15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                result.detectedLanguage!.toUpperCase(),
                                style: tt.labelSmall?.copyWith(
                                  color: cs.secondary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.result});
  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final AppLocalizations t = AppLocalizations.of(context);
    final String localeCode = Localizations.localeOf(context).languageCode;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, ScrollController controller) => SingleChildScrollView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t.scannedOn(Formatters.date(result.createdAt, localeCode)),
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              t.extractedText,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
              ),
              child: SelectableText(
                result.text,
                style: tt.bodyLarge?.copyWith(height: 1.5),
              ),
            ),
            if (result.translation != null &&
                result.translation!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 18),
              Text(
                t.translatedText,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      cs.primary.withValues(alpha: .08),
                      cs.secondary.withValues(alpha: .08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                ),
                child: SelectableText(
                  result.translation!,
                  style: tt.bodyLarge?.copyWith(height: 1.5),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: result.text));
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(t.copied)));
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: Text(t.copy),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      context.read<ScanNotifier>().setCurrent(result);
                      Navigator.pop(context);
                      MainScaffold.goTo(context, 2);
                    },
                    icon: const Icon(Icons.translate_rounded),
                    label: Text(t.translate),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.t});
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: .1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.inbox_rounded, size: 64, color: cs.primary),
            ),
            const SizedBox(height: 18),
            Text(
              t.noHistory,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              t.noHistoryHint,
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
