import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/constants.dart';
import '../l10n/app_localizations.dart';
import '../notifier/locale_notifier.dart';
import '../notifier/scan_notifier.dart';
import '../notifier/theme_notifier.dart';
import '../utils/formatters.dart';

/// Settings: theme, language, clear history.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final ThemeNotifier theme = context.watch<ThemeNotifier>();
    final LocaleNotifier locale = context.watch<LocaleNotifier>();

    return SafeArea(
      child: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(pinned: true, title: Text(t.settings)),
          SliverPadding(
            padding: AppConstants.pagePadding,
            sliver: SliverList.list(
              children: <Widget>[
                _Section(
                  title: t.appearance,
                  children: <Widget>[
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(t.darkMode),
                      secondary: const Icon(Icons.dark_mode_outlined),
                      value: theme.isDark,
                      onChanged: (bool v) =>
                          context.read<ThemeNotifier>().toggleDark(v),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _Section(
                  title: t.language,
                  children: <Widget>[
                    _LangChoice(
                      code: 'auto',
                      label: t.auto,
                      flag: '⚙️',
                      selected: locale.codeOrAuto == 'auto',
                    ),
                    _LangChoice(
                      code: 'en',
                      label: t.english,
                      flag: Formatters.languageFlag('en'),
                      selected: locale.codeOrAuto == 'en',
                    ),
                    _LangChoice(
                      code: 'fr',
                      label: t.french,
                      flag: Formatters.languageFlag('fr'),
                      selected: locale.codeOrAuto == 'fr',
                    ),
                    _LangChoice(
                      code: 'ar',
                      label: t.arabic,
                      flag: Formatters.languageFlag('ar'),
                      selected: locale.codeOrAuto == 'ar',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _Section(
                  title: t.history,
                  children: <Widget>[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.delete_sweep_outlined,
                        color: cs.error,
                      ),
                      title: Text(
                        t.clearHistory,
                        style: TextStyle(color: cs.error),
                      ),
                      onTap: () => _confirmClear(context),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _Section(
                  title: t.about,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        t.aboutText,
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Center(
                  child: Text(
                    'VisionText · v1.0.0',
                    style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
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
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            title,
            style: tt.labelLarge?.copyWith(
              color: cs.onSurfaceVariant,
              letterSpacing: .8,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _LangChoice extends StatelessWidget {
  const _LangChoice({
    required this.code,
    required this.label,
    required this.flag,
    required this.selected,
  });

  final String code;
  final String label;
  final String flag;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Text(flag, style: const TextStyle(fontSize: 22)),
      title: Text(label),
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: cs.primary)
          : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
      onTap: () => context.read<LocaleNotifier>().setByCode(code),
    );
  }
}
