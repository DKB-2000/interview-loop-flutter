// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$CredentialsRequestApiModelToJson(
  CredentialsRequestApiModel instance,
) => <String, dynamic>{'email': instance.email, 'password': instance.password};

Map<String, dynamic> _$RefreshTokenRequestApiModelToJson(
  RefreshTokenRequestApiModel instance,
) => <String, dynamic>{'refreshToken': instance.refreshToken};

TokenResponseApiModel _$TokenResponseApiModelFromJson(
  Map<String, dynamic> json,
) => TokenResponseApiModel(
  accessToken: json['accessToken'] as String,
  refreshToken: json['refreshToken'] as String,
  expiresIn: (json['expiresIn'] as num).toInt(),
);

AccountApiModel _$AccountApiModelFromJson(Map<String, dynamic> json) =>
    AccountApiModel(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String,
    );
