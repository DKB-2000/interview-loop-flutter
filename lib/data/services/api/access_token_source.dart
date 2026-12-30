import '../../../utils/result.dart';

/// An access token and the session it belongs to, so that a request is never
/// retried under a different account.
class AccessToken {
  const AccessToken(this.value, {required this.sessionId});

  final String value;
  final int sessionId;
}

/// Where `ApiClient` gets the token for `Authorization: Bearer`.
abstract interface class AccessTokenSource {
  /// The current token, or `null` without a session.
  Future<AccessToken?> current();

  /// A replacement for [rejected], which the server answered with 401.
  ///
  /// `UnauthorizedException` when the session has ended; any other error
  /// means the refresh failed for now and the session is kept.
  Future<Result<AccessToken>> renew(AccessToken rejected);
}
