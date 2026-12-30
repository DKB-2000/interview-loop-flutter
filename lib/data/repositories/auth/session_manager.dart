import 'package:flutter/foundation.dart';

import '../../../domain/models/app_exception.dart';
import '../../../domain/models/auth.dart';
import '../../../utils/result.dart';
import '../../services/api/access_token_source.dart';
import '../../services/api/auth_api_client.dart';
import '../../services/api/models/auth_api_model.dart';
import '../../services/auth/token_storage.dart';

/// Owns the session (token pair, saved email, state): keeps it in memory and
/// in [TokenStorage], and renews the token for `ApiClient`. Used by
/// `AuthRepositoryRemote`; the UI sees only the repository.
class SessionManager implements AccessTokenSource {
  SessionManager({required this._authApiClient, required this._tokenStorage});

  final AuthApiClient _authApiClient;
  final TokenStorage _tokenStorage;

  final _state = ValueNotifier(const AuthState.unknown());
  AuthTokens? _tokens;
  String? _email;

  /// Changes with every sign-in and sign-out, so that work started in an
  /// earlier session cannot affect a later one.
  int _sessionId = 0;

  Future<void>? _loading;
  Future<Result<AccessToken>>? _refreshing;
  Future<void> _storageWork = Future.value();

  bool _deletingAccount = false;
  bool _deletionUnconfirmed = false;

  ValueListenable<AuthState> get state => _state;

  String? get savedEmail => _email;

  /// Reads the stored session on the first call.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    StoredSession? stored;
    var reason = SignOutReason.none;
    try {
      stored = await _tokenStorage.read();
    } on Exception {
      reason = SignOutReason.storageError;
    }
    // A sign-in may have finished first.
    if (_state.value.status != AuthStatus.unknown) return;
    _tokens = stored?.tokens;
    _email = stored?.email;
    if (reason == SignOutReason.storageError) await _persist(); // Deletes it.
    if (_state.value.status != AuthStatus.unknown) return;
    _state.value = _tokens == null
        ? AuthState.signedOut(reason)
        : const AuthState.signedIn();
  }

  /// Starts a session with [tokens].
  Future<void> signIn(
    AuthTokens tokens, {
    required String email,
    bool newAccount = false,
  }) => _setSession(tokens, email, AuthState.signedIn(newAccount: newAccount));

  /// Ends the session on this device and returns its refresh token, if any,
  /// for revoking.
  Future<String?> signOut() async {
    await load();
    final refreshToken = _tokens?.refreshToken;
    await _setSession(
      null,
      null,
      const AuthState.signedOut(SignOutReason.none),
    );
    return refreshToken;
  }

  /// Runs [request] and saves the email in its answer, unless the session
  /// has changed meanwhile.
  Future<Result<T>> updateEmail<T>(
    Future<Result<T>> Function() request,
    String Function(T value) emailOf,
  ) async {
    await load();
    final sessionId = _sessionId;
    final result = await request();
    if (result case Ok(:final value)
        when sessionId == _sessionId &&
            _tokens != null &&
            emailOf(value) != _email) {
      _email = emailOf(value);
      await _persist();
    }
    return result;
  }

  /// Runs the account deletion [request] and ends the session when it
  /// succeeds. While it runs, a rejected refresh ends the session with
  /// [SignOutReason.deleteNeedsLogin].
  Future<Result<void>> deleteAccount(
    Future<Result<void>> Function() request,
  ) async {
    await load();
    final sessionId = _sessionId;
    _deletingAccount = true;
    final Result<void> result;
    try {
      result = await request();
    } finally {
      if (sessionId == _sessionId) _deletingAccount = false;
    }
    switch (result) {
      case Ok():
        // Not if the user has started another session meanwhile.
        if (sessionId == _sessionId || _tokens == null) {
          await _setSession(
            null,
            null,
            const AuthState.signedOut(SignOutReason.accountDeleted),
          );
        }
      case Error(error: NetworkException()) when sessionId == _sessionId:
        _deletionUnconfirmed = true;
      case Error():
    }
    return result;
  }

  /// Tells the server that [refreshToken] is no longer needed (best effort).
  Future<void> revoke(String refreshToken) => _authApiClient.logout(
    RefreshTokenRequestApiModel(refreshToken: refreshToken),
  );

  @override
  Future<AccessToken?> current() async {
    await load();
    return _currentToken;
  }

  AccessToken? get _currentToken => switch (_tokens) {
    final tokens? => AccessToken(tokens.accessToken, sessionId: _sessionId),
    null => null,
  };

  @override
  Future<Result<AccessToken>> renew(AccessToken rejected) async {
    final current = _currentToken;
    if (current == null || rejected.sessionId != _sessionId) {
      return const Result.error(UnauthorizedException('session ended'));
    }
    // Another request already renewed it.
    if (current.value != rejected.value) return Result.ok(current);

    // The refresh token is single use: everyone waits for the same call.
    if (_refreshing case final refreshing?) return refreshing;
    final refreshing = _refresh(_tokens!, _sessionId);
    _refreshing = refreshing;
    try {
      return await refreshing;
    } finally {
      if (identical(_refreshing, refreshing)) _refreshing = null;
    }
  }

  Future<Result<AccessToken>> _refresh(AuthTokens tokens, int sessionId) async {
    final result = await _authApiClient.refresh(
      RefreshTokenRequestApiModel(refreshToken: tokens.refreshToken),
    );
    if (sessionId != _sessionId) {
      // Signed out meanwhile: drop the new pair and revoke it.
      if (result case Ok(:final value)) revoke(value.refreshToken).ignore();
      return const Result.error(UnauthorizedException('session ended'));
    }
    switch (result) {
      case Ok(:final value):
        _tokens = AuthTokens(
          accessToken: value.accessToken,
          refreshToken: value.refreshToken,
        );
        final renewed = _currentToken!;
        await _persist();
        return Result.ok(renewed);
      case Error(:final error):
        // Only a 401 ends the session; keep it for network errors and 5xx.
        if (error is UnauthorizedException) {
          final deletion = _deletingAccount || _deletionUnconfirmed;
          await _setSession(
            null,
            _email,
            AuthState.signedOut(
              deletion
                  ? SignOutReason.deleteNeedsLogin
                  : SignOutReason.sessionExpired,
              deletionUnconfirmed: _deletionUnconfirmed,
            ),
          );
        }
        return Result.error(error);
    }
  }

  Future<void> _setSession(AuthTokens? tokens, String? email, AuthState state) {
    _sessionId++;
    _tokens = tokens;
    _email = email;
    _refreshing = null;
    _deletingAccount = false;
    _deletionUnconfirmed = false;
    // Before notifying: a listener may start the next session.
    final persisted = _persist();
    _state.value = state;
    return persisted;
  }

  /// Stores the current state. Runs one at a time and reads the state when it
  /// starts, so the last change always wins. A failure is ignored: the
  /// session works in memory until the app restarts.
  Future<void> _persist() => _storageWork = _storageWork.then((_) async {
    try {
      if (_tokens == null && _email == null) {
        await _tokenStorage.clear();
      } else {
        await _tokenStorage.write(
          StoredSession(tokens: _tokens, email: _email),
        );
      }
    } on Exception {
      // See above.
    }
  });
}
