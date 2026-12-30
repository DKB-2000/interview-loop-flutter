import 'package:flutter/foundation.dart';

import '../../../data/repositories/app_info/app_info_repository.dart';
import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/app_version.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// View model for screen 14 (설정): the app version, and the account when the
/// build requires login.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._appInfoRepository, this._authRepository}) {
    load = Command0(_load);
    loadAccount = Command0(_loadAccount)..addListener(_notify);
  }

  final AppInfoRepository _appInfoRepository;

  /// `null` in a build without login.
  final AuthRepository? _authRepository;

  /// Reads the app version.
  late final Command0<void> load;

  /// Fetches the account. The saved email is shown meanwhile.
  late final Command0<void> loadAccount;

  AppVersion? _version;
  String? _email;
  bool _disposed = false;

  /// `null` while loading or when it could not be read.
  AppVersion? get version => _version;

  /// Whether to show the 계정 section.
  bool get hasAccount => _authRepository != null;

  /// The account's email; `null` until it is known.
  String? get email => _email ?? _authRepository?.savedEmail;

  /// Whether the account could not be loaded and no email is known.
  bool get accountFailed => loadAccount.error && email == null;

  /// Ends the session on this device; always succeeds.
  Future<void> logout() async => _authRepository?.logout();

  Future<Result<void>> _loadAccount() async {
    final repository = _authRepository;
    if (repository == null) return const Result.ok(null);
    switch (await repository.getAccount()) {
      case Ok(:final value):
        _email = value.email;
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  Future<Result<void>> _load() async {
    final result = await _appInfoRepository.getAppVersion();
    switch (result) {
      case Ok(:final value):
        _version = value;
        _notify();
        return const Result.ok(null);
      case Error(:final error):
        _notify();
        return Result.error(error);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    load.dispose();
    loadAccount.dispose();
    super.dispose();
  }
}
