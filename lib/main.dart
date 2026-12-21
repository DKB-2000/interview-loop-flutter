import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'config/dependencies.dart';
import 'ui/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_pretendardLicense);
  runApp(InterviewLoopApp(dependencies: AppDependencies.remote()));
}

/// Pretendard is bundled under SIL OFL 1.1; show it on the licenses page.
Stream<LicenseEntry> _pretendardLicense() async* {
  final text = await rootBundle.loadString(
    'assets/licenses/Pretendard-OFL.txt',
  );
  yield LicenseEntryWithLineBreaks(const ['Pretendard'], text);
}
