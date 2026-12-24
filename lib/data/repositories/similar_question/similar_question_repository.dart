import '../../../domain/models/similar_group.dart';
import '../../../domain/models/similar_question.dart';
import '../../../utils/result.dart';

/// Source of truth for similar-question candidates (비슷한 질문 후보):
/// per-question candidates (09) and groups of similarly worded questions
/// (11's "비슷한 질문" view and its group detail).
abstract class SimilarQuestionRepository {
  /// Candidates for question [questionId], best first (server order).
  /// `NotFoundException` for an unknown question.
  Future<Result<SimilarQuestions>> getSimilarQuestions(int questionId);

  /// Every group of 2+ questions, in server order (most companies first;
  /// then lower average, null last; then most recent). Includes
  /// one-company groups; 11 splits them locally.
  Future<Result<List<SimilarGroup>>> getSimilarGroups();

  /// One group with its members, newest interview first.
  /// `NotFoundException` when the id is stale (groups are recomputed on
  /// every request).
  Future<Result<SimilarGroupDetail>> getSimilarGroup(int groupId);
}
