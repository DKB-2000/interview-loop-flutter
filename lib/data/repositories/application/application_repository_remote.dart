import '../../../domain/models/app_exception.dart';
import '../../../domain/models/application.dart';
import '../../../domain/models/application_input.dart';
import '../../../domain/models/application_query.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_dates.dart';
import '../../services/api/models/application_api_model.dart';
import 'application_repository.dart';

/// [ApplicationRepository] backed by the REST API.
class ApplicationRepositoryRemote implements ApplicationRepository {
  ApplicationRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<PagedList<Application>>> getApplications({
    required ApplicationFilter filter,
    required int page,
  }) async {
    final result = await _apiClient.getApplications(
      result: filter.result?.apiValue,
      stageType: filter.stageType?.apiValue,
      page: page,
      size: ApplicationRepository.pageSize,
      sort: filter.sort.apiValue,
    );
    switch (result) {
      case Ok(:final value):
        try {
          return Result.ok(
            PagedList(
              items: value.content.map(toDomain).toList(growable: false),
              page: value.page,
              totalElements: value.totalElements,
              hasNext: value.hasNext,
            ),
          );
        } on UnexpectedResponseException catch (e) {
          return Result.error(e);
        }
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  Future<Result<Application>> getApplication(int id) async =>
      _mapOne(await _apiClient.getApplication(id));

  @override
  Future<Result<Application>> createApplication(
    ApplicationInput input, {
    required StageChange stage,
  }) async => _mapOne(
    await _apiClient.postApplication(
      ApplicationCreateRequestApiModel(
        companyName: input.companyName.trim(),
        position: input.position.trim(),
        source: input.source.apiValue,
        jobPostingUrl: _trimToNull(input.jobPostingUrl),
        deadline: _date(input.deadline),
        appliedAt: _date(input.appliedAt),
        stageType: stage.stageType.apiValue,
        stageName: _trimToNull(stage.stageName),
        memo: _trimToNull(input.memo),
      ),
    ),
  );

  @override
  Future<Result<Application>> updateApplication(
    int id,
    ApplicationInput input,
  ) async => _mapOne(
    await _apiClient.putApplication(
      id,
      ApplicationUpdateRequestApiModel(
        companyName: input.companyName.trim(),
        position: input.position.trim(),
        source: input.source.apiValue,
        jobPostingUrl: _trimToNull(input.jobPostingUrl),
        deadline: _date(input.deadline),
        appliedAt: _date(input.appliedAt),
        memo: _trimToNull(input.memo),
      ),
    ),
  );

  @override
  Future<Result<Application>> changeResult(
    int id,
    ApplicationResult result,
  ) async => _mapOne(
    await _apiClient.patchApplicationResult(
      id,
      ResultUpdateRequestApiModel(result: result.apiValue),
    ),
  );

  @override
  Future<Result<Application>> changeStage(int id, StageChange change) async =>
      _mapOne(
        await _apiClient.patchApplicationStage(
          id,
          StageUpdateRequestApiModel(
            stageType: change.stageType.apiValue,
            stageName: _trimToNull(change.stageName),
          ),
        ),
      );

  @override
  Future<Result<void>> deleteApplication(int id) =>
      _apiClient.deleteApplication(id);

  Result<Application> _mapOne(Result<ApplicationApiModel> result) {
    switch (result) {
      case Ok(:final value):
        try {
          return Result.ok(toDomain(value));
        } on UnexpectedResponseException catch (e) {
          return Result.error(e);
        }
      case Error(:final error):
        return Result.error(error);
    }
  }

  /// Maps the API model to the domain model. Throws
  /// [UnexpectedResponseException] for an unknown `result` value.
  static Application toDomain(ApplicationApiModel model) {
    final result = ApplicationResult.tryFromApiValue(model.result);
    if (result == null) {
      throw UnexpectedResponseException('unknown result: ${model.result}');
    }
    return Application(
      id: model.id,
      companyName: model.companyName,
      position: model.position,
      source: ApplicationSource.fromApiValue(model.source),
      jobPostingUrl: _blankToNull(model.jobPostingUrl),
      deadline: model.deadline,
      appliedAt: model.appliedAt,
      stageType: StageType.fromApiValue(model.stageType),
      stageName: _blankToNull(model.stageName),
      result: result,
      memo: _blankToNull(model.memo),
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
  }
}

String? _blankToNull(String? value) =>
    value == null || value.trim().isEmpty ? null : value;

/// Trimmed [value], or `null` when it is blank (request bodies).
String? _trimToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

String? _date(DateTime? date) => date == null ? null : formatApiDate(date);
