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

/// Whether the app needs an account: login before everything else, and the
/// account section in 설정.
///
/// `flutter run --dart-define=REQUIRE_LOGIN=true`. Off by default only while
/// the backend has no auth endpoints. MUST become true before release
/// (decided 2026-12-29).
const bool requireLogin = bool.fromEnvironment('REQUIRE_LOGIN');

/// Whether tab 3 shows 13 약점 노트 instead of the "준비 중" placeholder. While
/// off, the app never calls the weakness note endpoints.
///
/// `flutter run --dart-define=WEAKNESS_NOTE=true`. Off by default only while
/// the backend has no `GET /weakness-notes` and
/// `PUT /questions/{id}/prepared`.
const bool weaknessNote = bool.fromEnvironment('WEAKNESS_NOTE');

/// Public https URL of the privacy policy, or `null` while it is undecided
/// (handoff 14 API gap 5). The links to it (설정, 회원가입) are hidden while
/// it is `null`; a release build must have it.
///
/// `--dart-define=PRIVACY_POLICY_URL=https://...`
const String? privacyPolicyUrl = bool.hasEnvironment('PRIVACY_POLICY_URL')
    ? String.fromEnvironment('PRIVACY_POLICY_URL')
    : null;
