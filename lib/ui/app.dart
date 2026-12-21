import 'package:material_ui/material_ui.dart';

import '../config/dependencies.dart';
import '../l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'shell/app_shell.dart';

/// Root widget: theme from design/tokens.md, Korean localization, shell.
class InterviewLoopApp extends StatelessWidget {
  const InterviewLoopApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AppShell(dependencies: dependencies),
    );
  }
}
