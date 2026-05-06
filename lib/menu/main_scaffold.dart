import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../pages/history_page.dart';
import '../pages/home_page.dart';
import '../pages/ocr_page.dart';
import '../pages/settings_page.dart';
import '../pages/translation_page.dart';

/// Root scaffold with a Material 3 [NavigationBar] holding the main sections.
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key, this.initialIndex = 0});

  final int initialIndex;

  /// Switch to [index] from any descendant widget.
  static void goTo(BuildContext context, int index) {
    final MainScaffoldState? state = context
        .findAncestorStateOfType<MainScaffoldState>();
    state?.setIndex(index);
  }

  @override
  State<MainScaffold> createState() => MainScaffoldState();
}

class MainScaffoldState extends State<MainScaffold> {
  late int _index = widget.initialIndex;

  static const List<Widget> _pages = <Widget>[
    HomePage(),
    OcrPage(),
    TranslationPage(),
    HistoryPage(),
    SettingsPage(),
  ];

  void setIndex(int i) {
    if (i < 0 || i >= _pages.length) return;
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (Widget child, Animation<double> anim) =>
            FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .03),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
        child: KeyedSubtree(key: ValueKey<int>(_index), child: _pages[_index]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: setIndex,
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: const Icon(Icons.auto_awesome),
            label: t.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.document_scanner_outlined),
            selectedIcon: const Icon(Icons.document_scanner),
            label: t.ocr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.translate_outlined),
            selectedIcon: const Icon(Icons.translate),
            label: t.translation,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: t.history,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: t.settings,
          ),
        ],
      ),
    );
  }
}
