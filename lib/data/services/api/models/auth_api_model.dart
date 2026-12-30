import 'package:json_annotation/json_annotation.dart';

part 'auth_api_model.g.dart';

// Do not add toString to the models that hold a password or token.

/// Body of `POST /auth/signup` and `POST /auth/login`.
@JsonSerializable(createFactory: false)
class CredentialsRequestApiModel {
  const CredentialsRequestApiModel({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  Map<String, dynamic> toJson() => _$CredentialsRequestApiModelToJson(this);
}

/// Body of `POST /auth/refresh` and `POST /auth/logout`.
@JsonSerializable(createFactory: false)
class RefreshTokenRequestApiModel {
  const RefreshTokenRequestApiModel({required this.refreshToken});

  final String refreshToken;

  Map<String, dynamic> toJson() => _$RefreshTokenRequestApiModelToJson(this);
}

/// `TokenResponse` from sign-up, login and refresh.
@JsonSerializable(createToJson: false)
class TokenResponseApiModel {
  const TokenResponseApiModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });

  factory TokenResponseApiModel.fromJson(Map<String, dynamic> json) =>
      _$TokenResponseApiModelFromJson(json);

  final String accessToken;
  final String refreshToken;

  /// Access token lifetime in seconds. Not used: the app refreshes on 401,
  /// which does not depend on the device clock.
  final int expiresIn;
}

/// Response of `GET /me`.
@JsonSerializable(createToJson: false)
class AccountApiModel {
  const AccountApiModel({required this.id, required this.email});

  factory AccountApiModel.fromJson(Map<String, dynamic> json) =>
      _$AccountApiModelFromJson(json);

  final int id;
  final String email;
}
