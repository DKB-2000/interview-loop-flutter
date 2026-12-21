import 'package:interview_loop/l10n/app_localizations.dart';
import 'package:interview_loop/ui/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps [home] in a MaterialApp with the app theme and Korean localization.
Widget testApp(Widget home, {ThemeMode themeMode = ThemeMode.light}) {
  return MaterialApp(
    theme: buildLightTheme(),
    darkTheme: buildDarkTheme(),
    themeMode: themeMode,
    locale: const Locale('ko'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}
