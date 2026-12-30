import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../utils/result.dart';
import 'api_transport.dart';
import 'models/auth_api_model.dart';

/// Stateless HTTP wrapper for `/auth/*`.
///
/// Separate from `ApiClient` so that these calls can never carry a Bearer
/// header or start a token refresh: a 401 here is always the final answer.
class AuthApiClient {
  AuthApiClient({
    required String baseUrl,
    required this._httpClient,
    this._timeout = const Duration(seconds: 15),
  }) : _baseUri = Uri.parse(baseUrl);

  final Uri _baseUri;
  final http.Client _httpClient;
  final Duration _timeout;

  /// `POST /auth/signup`. 400 with field errors; 409 when the email is used.
  Future<Result<TokenResponseApiModel>> signUp(
    CredentialsRequestApiModel request,
  ) => _post('/auth/signup', request.toJson(), _tokens);

  /// `POST /auth/login`. 401 for a wrong email or password.
  Future<Result<TokenResponseApiModel>> login(
    CredentialsRequestApiModel request,
  ) => _post('/auth/login', request.toJson(), _tokens);

  /// `POST /auth/refresh`. The sent token is dead afterwards. 401 when it is
  /// expired, used or unknown.
  Future<Result<TokenResponseApiModel>> refresh(
    RefreshTokenRequestApiModel request,
  ) => _post('/auth/refresh', request.toJson(), _tokens);

  /// `POST /auth/logout`. 204 also for an unknown token.
  Future<Result<void>> logout(RefreshTokenRequestApiModel request) =>
      _post<void>('/auth/logout', request.toJson(), null);

  static TokenResponseApiModel _tokens(Object? json) =>
      TokenResponseApiModel.fromJson(json as Map<String, dynamic>);

  Future<Result<T>> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Object? json)? parse,
  ) async {
    final response = await exchange(
      () => _httpClient.post(
        _baseUri.replace(path: '${_baseUri.path}$path'),
        headers: jsonHeaders,
        body: jsonEncode(body),
      ),
      _timeout,
    );
    return switch (response) {
      Ok(:final value) => mapResponse(value, parse, secretBody: true),
      Error(:final error) => Result.error(error),
    };
  }
}
