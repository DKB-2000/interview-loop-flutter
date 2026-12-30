import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_storage.dart';

/// [TokenStorage] in Android Keystore-encrypted preferences
/// (`flutter_secure_storage`). Excluded from backup in the manifest.
class TokenStorageSecure implements TokenStorage {
  const TokenStorageSecure({this._storage = const FlutterSecureStorage()});

  final FlutterSecureStorage _storage;

  /// One entry for everything, so a crash can never leave a mixed state.
  static const _key = 'auth_session';

  /// The plugin's default silently deletes unreadable data and answers "no
  /// value"; the login screen has to know the difference.
  static const _reportErrors = AndroidOptions(resetOnError: false);

  /// Also replaces a broken Keystore key, which would make a plain delete
  /// fail.
  static const _resetOnErrors = AndroidOptions(resetOnError: true);

  @override
  Future<StoredSession?> read() async {
    final value = await _storage.read(key: _key, aOptions: _reportErrors);
    if (value == null) return null;
    try {
      final json = jsonDecode(value) as Map<String, dynamic>;
      final accessToken = json['accessToken'] as String?;
      final refreshToken = json['refreshToken'] as String?;
      return StoredSession(
        tokens: accessToken == null || refreshToken == null
            ? null
            : AuthTokens(accessToken: accessToken, refreshToken: refreshToken),
        email: json['email'] as String?,
      );
    } on Object {
      // Not rethrown: the original error would quote the tokens.
      throw const FormatException('unreadable stored session');
    }
  }

  @override
  Future<void> write(StoredSession session) => _storage.write(
    key: _key,
    value: jsonEncode({
      'accessToken': ?session.tokens?.accessToken,
      'refreshToken': ?session.tokens?.refreshToken,
      'email': ?session.email,
    }),
    aOptions: _reportErrors,
  );

  @override
  Future<void> clear() => _storage.delete(key: _key, aOptions: _resetOnErrors);
}
