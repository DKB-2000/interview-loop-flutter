/// The token pair of a session. Never log it (no toString on purpose).
class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}

/// What is kept on the device between app starts. After a session expires,
/// only [email] is left.
class StoredSession {
  const StoredSession({this.tokens, this.email});

  final AuthTokens? tokens;
  final String? email;
}

/// Keeps the [StoredSession] on the device. Methods throw on failure.
abstract interface class TokenStorage {
  /// The stored session, or `null` when nothing is stored. Throws when there
  /// is something that cannot be read.
  Future<StoredSession?> read();

  /// Replaces the stored session.
  Future<void> write(StoredSession session);

  /// Removes everything, also when it cannot be read.
  Future<void> clear();
}
