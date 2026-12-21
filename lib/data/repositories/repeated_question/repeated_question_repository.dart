import '../../../domain/models/question.dart';
import '../../../domain/models/repeated_question.dart';
import '../../../utils/result.dart';

/// Source of truth for repeated questions (반복 질문), grouped by category.
abstract class RepeatedQuestionRepository {
  /// The server default and the value screen 11 uses.
  static const defaultMinCount = 2;

  /// Categories asked at least [minCount] times, most asked first (ties:
  /// lower average first). `null` [type] = every type.
  Future<Result<List<RepeatedCategory>>> getRepeatedCategories({
    QuestionType? type,
    int minCount = defaultMinCount,
  });

  /// Every question of a category with its company, newest interview first.
  /// `NotFoundException` for an unknown category.
  Future<Result<List<CategoryQuestion>>> getCategoryQuestions(int categoryId);
}
