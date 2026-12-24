import '../../../domain/models/similar_question.dart';
import '../../../utils/result.dart';

/// Source of truth for similar-question candidates (비슷한 질문 후보).
abstract class SimilarQuestionRepository {
  /// Candidates for question [questionId], best first (server order).
  /// `NotFoundException` for an unknown question.
  Future<Result<SimilarQuestions>> getSimilarQuestions(int questionId);
}
