import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'config/dependencies.dart';
import 'l10n/app_localizations.dart';
import 'ui/app.dart';
import 'ui/settings/server_model_notices.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_pretendardLicense);
  LicenseRegistry.addLicense(_serverModelLicenses);
  runApp(InterviewLoopApp(dependencies: AppDependencies.remote()));
}

/// The server-side similarity models (CC BY-SA 4.0 attribution), with the
/// same text as the licenses page cards. The app is Korean only.
Stream<LicenseEntry> _serverModelLicenses() async* {
  final l10n = await AppLocalizations.delegate.load(const Locale('ko'));
  yield* Stream.fromIterable(serverModelLicenseEntries(l10n));
}

/// Pretendard is bundled under SIL OFL 1.1; show it on the licenses page.
Stream<LicenseEntry> _pretendardLicense() async* {
  final text = await rootBundle.loadString(
    'assets/licenses/Pretendard-OFL.txt',
  );
  yield LicenseEntryWithLineBreaks(const ['Pretendard'], text);
}
