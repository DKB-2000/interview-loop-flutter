import 'package:flutter/foundation.dart';

import '../../../domain/models/auth.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/auth_api_client.dart';
import '../../services/api/models/auth_api_model.dart';
import '../../services/auth/token_storage.dart';
import '../mapping.dart';
import 'auth_repository.dart';
import 'session_manager.dart';

/// [AuthRepository] backed by the REST API.
class AuthRepositoryRemote implements AuthRepository {
  AuthRepositoryRemote({
    required this._authApiClient,
    required this._apiClient,
    required this._sessionManager,
  });

  final AuthApiClient _authApiClient;
  final ApiClient _apiClient;
  final SessionManager _sessionManager;

  @override
  ValueListenable<AuthState> get state => _sessionManager.state;

  @override
  String? get savedEmail => _sessionManager.savedEmail;

  @override
  Future<AuthState> restore() async {
    await _sessionManager.load();
    return state.value;
  }

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
  }) async => _startSession(
    email,
    await _authApiClient.signUp(_credentials(email, password)),
    newAccount: true,
  );

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) async => _startSession(
    email,
    await _authApiClient.login(_credentials(email, password)),
  );

  @override
  Future<void> logout() async {
    final refreshToken = await _sessionManager.signOut();
    if (refreshToken != null) _sessionManager.revoke(refreshToken).ignore();
  }

  @override
  Future<Result<Account>> getAccount() async => mapOne(
    await _sessionManager.updateEmail(_apiClient.getMe, (model) => model.email),
    (model) => Account(id: model.id, email: model.email),
  );

  @override
  Future<Result<void>> deleteAccount() =>
      _sessionManager.deleteAccount(_apiClient.deleteMe);

  /// The password is sent exactly as typed.
  CredentialsRequestApiModel _credentials(String email, String password) =>
      CredentialsRequestApiModel(email: email.trim(), password: password);

  Future<Result<void>> _startSession(
    String email,
    Result<TokenResponseApiModel> result, {
    bool newAccount = false,
  }) async {
    switch (result) {
      case Ok(:final value):
        await _sessionManager.signIn(
          AuthTokens(
            accessToken: value.accessToken,
            refreshToken: value.refreshToken,
          ),
          email: email.trim(),
          newAccount: newAccount,
        );
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }
}
