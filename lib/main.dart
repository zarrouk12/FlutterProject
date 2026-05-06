import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/constants.dart';
import 'config/theme.dart';
import 'l10n/app_localizations.dart';
import 'menu/main_scaffold.dart';
import 'notifier/locale_notifier.dart';
import 'notifier/scan_notifier.dart';
import 'notifier/theme_notifier.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final StorageService storage = StorageService(prefs);

  runApp(VisionTextApp(prefs: prefs, storage: storage));
}

class VisionTextApp extends StatelessWidget {
  const VisionTextApp({super.key, required this.prefs, required this.storage});

  final SharedPreferences prefs;
  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <ChangeNotifierProvider<dynamic>>[
        ChangeNotifierProvider<ThemeNotifier>(
          create: (_) => ThemeNotifier(prefs),
        ),
        ChangeNotifierProvider<LocaleNotifier>(
          create: (_) => LocaleNotifier(prefs),
        ),
        ChangeNotifierProvider<ScanNotifier>(
          create: (_) => ScanNotifier(storage),
        ),
      ],
      child: Consumer2<ThemeNotifier, LocaleNotifier>(
        builder:
            (
              BuildContext context,
              ThemeNotifier theme,
              LocaleNotifier locale,
              _,
            ) {
              return MaterialApp(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: theme.mode,
                locale: locale.locale,
                supportedLocales: AppConstants.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: const MainScaffold(),
              );
            },
      ),
    );
  }
}
