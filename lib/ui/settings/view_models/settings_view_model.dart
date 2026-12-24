import 'package:flutter/foundation.dart';

import '../../../data/repositories/app_info/app_info_repository.dart';
import '../../../domain/models/app_version.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// View model for screen 14 (설정), pre-auth build (handoff 14 frame 2):
/// only the 정보 section, so the only data is the app version.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._appInfoRepository}) {
    load = Command0(_load);
  }

  final AppInfoRepository _appInfoRepository;

  /// Reads the app version.
  late final Command0<void> load;

  AppVersion? _version;
  bool _disposed = false;

  /// `null` while loading or when it could not be read.
  AppVersion? get version => _version;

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
    super.dispose();
  }
}
