enum AuthStatus {
  /// The stored session has not been read yet (app start).
  unknown,
  signedOut,
  signedIn,
}

/// Why there is no session; decides the notice on the login screen
/// (handoff 01 "Arriving at 02").
enum SignOutReason {
  /// First launch or logout: no notice.
  none,

  /// The server rejected the refresh token.
  sessionExpired,

  /// The stored session could not be read and was deleted.
  storageError,

  /// The server rejected the refresh token during an account deletion.
  deleteNeedsLogin,

  accountDeleted,
}

/// The session state. Status and reason change together, so one ended
/// session is one change.
class AuthState {
  const AuthState.unknown() : this._(AuthStatus.unknown);

  const AuthState.signedIn({bool newAccount = false})
    : this._(AuthStatus.signedIn, SignOutReason.none, false, newAccount);

  const AuthState.signedOut(
    SignOutReason reason, {
    bool deletionUnconfirmed = false,
  }) : this._(AuthStatus.signedOut, reason, deletionUnconfirmed);

  const AuthState._(
    this.status, [
    this.reason = SignOutReason.none,
    this.deletionUnconfirmed = false,
    this.newAccount = false,
  ]);

  final AuthStatus status;

  /// [SignOutReason.none] unless [status] is [AuthStatus.signedOut].
  final SignOutReason reason;

  /// With [SignOutReason.deleteNeedsLogin]: an earlier deletion got no
  /// answer, so the account may already be gone (handoff 14, API gap 3).
  final bool deletionUnconfirmed;

  /// The session started with a sign-up.
  final bool newAccount;

  @override
  bool operator ==(Object other) =>
      other is AuthState &&
      other.status == status &&
      other.reason == reason &&
      other.deletionUnconfirmed == deletionUnconfirmed &&
      other.newAccount == newAccount;

  @override
  int get hashCode =>
      Object.hash(status, reason, deletionUnconfirmed, newAccount);

  @override
  String toString() =>
      'AuthState(${status.name}, ${reason.name}, '
      'deletionUnconfirmed: $deletionUnconfirmed, newAccount: $newAccount)';
}

/// The signed-in user (`GET /me`).
class Account {
  const Account({required this.id, required this.email});

  final int id;
  final String email;
}
