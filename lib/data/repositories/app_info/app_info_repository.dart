import '../../../domain/models/app_version.dart';
import '../../../utils/result.dart';

/// Source of truth for information about the installed app.
abstract class AppInfoRepository {
  /// The installed version and build number.
  Future<Result<AppVersion>> getAppVersion();
}
