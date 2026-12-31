import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'config/app_config.dart';
import 'config/dependencies.dart';
import 'l10n/app_localizations.dart';
import 'ui/app.dart';
import 'ui/settings/server_model_notices.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_pretendardLicense);
  LicenseRegistry.addLicense(_serverModelLicenses);
  final dependencies = AppDependencies.remote();
  // The system splash stays until the first frame, so the app opens on the
  // right screen (handoff 01). Local data only, no network.
  if (requireLogin) await dependencies.authRepository.restore();
  runApp(
    InterviewLoopApp(
      dependencies: dependencies,
      requireLogin: requireLogin,
      weaknessNote: weaknessNote,
      privacyPolicyUrl: privacyPolicyUrl == null
          ? null
          : Uri.parse(privacyPolicyUrl!),
    ),
  );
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
