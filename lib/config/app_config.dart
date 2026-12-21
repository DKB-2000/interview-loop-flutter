/// Base URL of the interview-loop API.
///
/// Override at build time:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8080`.
/// The default `10.0.2.2` is the host machine's loopback as seen from the
/// Android emulator (cleartext is allowed for it in debug builds only).
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);
