import '../../../domain/models/application.dart';
import '../../../domain/models/application_input.dart';
import '../../../domain/models/application_query.dart';
import '../../../utils/result.dart';

/// Source of truth for applications (지원 내역).
abstract class ApplicationRepository {
  /// Default page size (backend default 20, max 100).
  static const pageSize = 20;

  /// Loads one page (starting at 0) matching [filter].
  Future<Result<PagedList<Application>>> getApplications({
    required ApplicationFilter filter,
    required int page,
  });

  /// Loads one application. `NotFoundException` when it does not exist.
  Future<Result<Application>> getApplication(int id);

  /// Creates an application (result starts as 진행 중) and returns it.
  /// `ValidationException` with field errors on 400.
  Future<Result<Application>> createApplication(
    ApplicationInput input, {
    required StageChange stage,
  });

  /// Replaces the basic information (not stage or result) and returns the
  /// updated application. `NotFoundException` when it no longer exists.
  Future<Result<Application>> updateApplication(int id, ApplicationInput input);

  /// Changes the result and returns the updated application.
  Future<Result<Application>> changeResult(int id, ApplicationResult result);

  /// Changes the stage and returns the updated application.
  /// `ConflictException` when the result is already final.
  Future<Result<Application>> changeStage(int id, StageChange change);

  /// Deletes the application and its interviews.
  Future<Result<void>> deleteApplication(int id);
}
