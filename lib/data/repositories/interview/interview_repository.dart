import '../../../domain/models/interview.dart';
import '../../../utils/result.dart';

/// Source of truth for interviews (면접 기록).
abstract class InterviewRepository {
  /// Interviews of one application, oldest first (API order).
  Future<Result<List<Interview>>> getInterviews(int applicationId);

  /// One interview. `NotFoundException` when it does not exist or does not
  /// belong to the application.
  Future<Result<Interview>> getInterview(int applicationId, int interviewId);

  /// Adds an interview to the application and returns it.
  /// `ValidationException` with field errors on 400, `NotFoundException`
  /// when the application no longer exists.
  Future<Result<Interview>> createInterview(
    int applicationId,
    InterviewInput input,
  );

  /// Replaces an interview and returns it. `NotFoundException` when the
  /// interview (or its application) no longer exists.
  Future<Result<Interview>> updateInterview(
    int applicationId,
    int interviewId,
    InterviewInput input,
  );

  /// Deletes an interview and its questions.
  Future<Result<void>> deleteInterview(int applicationId, int interviewId);
}
