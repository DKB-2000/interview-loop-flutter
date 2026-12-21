import '../../../domain/models/question.dart';
import '../../../utils/result.dart';

/// Source of truth for recorded questions (질문 기록).
abstract class QuestionRepository {
  /// Questions of one interview in input order (API order, id asc).
  Future<Result<List<Question>>> getQuestions(int interviewId);

  /// One question. `NotFoundException` when it was deleted.
  Future<Result<Question>> getQuestion(int id);

  /// Adds a question to the interview. `ValidationException` with field
  /// errors on 400; `NotFoundException` when the interview or the category
  /// no longer exists.
  Future<Result<Question>> createQuestion(int interviewId, QuestionInput input);

  /// Replaces a question. `NotFoundException` when the question or the
  /// category no longer exists.
  Future<Result<Question>> updateQuestion(int id, QuestionInput input);

  /// Deletes a question.
  Future<Result<void>> deleteQuestion(int id);
}
