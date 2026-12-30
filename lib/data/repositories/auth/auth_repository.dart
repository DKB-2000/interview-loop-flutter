import 'package:flutter/foundation.dart';

import '../../../domain/models/auth.dart';
import '../../../utils/result.dart';

/// Source of truth for the session and the signed-in account.
abstract class AuthRepository {
  /// The session state; changes on login, logout, account deletion and when
  /// the server ends the session, once per change. `unknown` until the stored
  /// session is read.
  ///
  /// The sign-out reason stays here until the next login, but not across an
  /// app restart.
  ValueListenable<AuthState> get state;

  /// The email of the last session, for prefilling the login form. Kept when
  /// a session expires; deleted on logout and account deletion. `null` until
  /// the stored session is read.
  String? get savedEmail;

  /// Reads the stored session (once) and returns the state. Does not call
  /// the server.
  Future<AuthState> restore();

  /// Creates an account and signs in. `ValidationException` with `email` /
  /// `password` errors on 400; `ConflictException` when the email is used.
  Future<Result<void>> signUp({
    required String email,
    required String password,
  });

  /// Signs in. `UnauthorizedException` for a wrong email or password (the
  /// API does not say which).
  Future<Result<void>> login({required String email, required String password});

  /// Signs out on this device. Always succeeds: the server is told in the
  /// background, and a failure there is ignored.
  Future<void> logout();

  /// The signed-in account.
  Future<Result<Account>> getAccount();

  /// Deletes the account with all its data and signs out
  /// (`accountDeleted`). If the server ends the session instead, the state
  /// becomes `deleteNeedsLogin`. The session is kept after other errors.
  Future<Result<void>> deleteAccount();
}
