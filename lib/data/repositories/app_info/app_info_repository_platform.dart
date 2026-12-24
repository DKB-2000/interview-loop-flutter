import 'package:package_info_plus/package_info_plus.dart';

import '../../../domain/models/app_version.dart';
import '../../../utils/result.dart';
import 'app_info_repository.dart';

/// [AppInfoRepository] reading the platform's package info
/// (`package_info_plus`, as handoff 14 specifies).
class AppInfoRepositoryPlatform implements AppInfoRepository {
  AppVersion? _cached;

  @override
  Future<Result<AppVersion>> getAppVersion() async {
    if (_cached case final cached?) return Result.ok(cached);
    try {
      final info = await PackageInfo.fromPlatform();
      final version = AppVersion(
        version: info.version,
        buildNumber: info.buildNumber,
      );
      _cached = version;
      return Result.ok(version);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }
}
