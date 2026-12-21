import '../../../domain/models/app_exception.dart';
import '../../../domain/models/interview.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_dates.dart';
import '../../services/api/models/interview_api_model.dart';
import 'interview_repository.dart';

/// [InterviewRepository] backed by the REST API.
class InterviewRepositoryRemote implements InterviewRepository {
  InterviewRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<List<Interview>>> getInterviews(int applicationId) async {
    final result = await _apiClient.getInterviews(applicationId);
    switch (result) {
      case Ok(:final value):
        try {
          return Result.ok(value.map(toDomain).toList(growable: false));
        } on UnexpectedResponseException catch (e) {
          return Result.error(e);
        }
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  Future<Result<Interview>> getInterview(
    int applicationId,
    int interviewId,
  ) async => _mapOne(await _apiClient.getInterview(applicationId, interviewId));

  @override
  Future<Result<Interview>> createInterview(
    int applicationId,
    InterviewInput input,
  ) async =>
      _mapOne(await _apiClient.postInterview(applicationId, _request(input)));

  @override
  Future<Result<Interview>> updateInterview(
    int applicationId,
    int interviewId,
    InterviewInput input,
  ) async => _mapOne(
    await _apiClient.putInterview(applicationId, interviewId, _request(input)),
  );

  @override
  Future<Result<void>> deleteInterview(int applicationId, int interviewId) =>
      _apiClient.deleteInterview(applicationId, interviewId);

  static InterviewRequestApiModel _request(InterviewInput input) {
    final review = input.review?.trim();
    return InterviewRequestApiModel(
      round: input.round,
      format: input.format.apiValue,
      interviewedAt: formatApiDateTime(input.interviewedAt),
      review: review == null || review.isEmpty ? null : review,
    );
  }

  Result<Interview> _mapOne(Result<InterviewApiModel> result) {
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
  /// [UnexpectedResponseException] for an unknown `format` value.
  static Interview toDomain(InterviewApiModel model) {
    final format = InterviewFormat.tryFromApiValue(model.format);
    if (format == null) {
      throw UnexpectedResponseException('unknown format: ${model.format}');
    }
    final review = model.review;
    return Interview(
      id: model.id,
      applicationId: model.applicationId,
      round: model.round,
      format: format,
      interviewedAt: model.interviewedAt,
      review: review == null || review.trim().isEmpty ? null : review,
    );
  }
}
