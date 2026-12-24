/// The installed app's version (`pubspec.yaml` `version`: name + build).
class AppVersion {
  const AppVersion({required this.version, required this.buildNumber});

  /// e.g. "1.0.0" (Android `versionName`).
  final String version;

  /// e.g. "1" (Android `versionCode`).
  final String buildNumber;
}
