import '../../../domain/models/question.dart';
import '../../../domain/models/repeated_question.dart';
import '../../../utils/result.dart';

/// Source of truth for repeated questions (반복 질문), grouped by category.
abstract class RepeatedQuestionRepository {
  /// The server default.
  static const defaultMinCount = 2;

  /// Categories asked at [minCount] or more distinct companies (backend
  /// commit e5a4544; earlier it counted questions), most asked first (ties:
  /// lower average first). `null` [type] = every type. Screen 11 sends
  /// `minCount=1` and splits by `companyCount` itself.
  Future<Result<List<RepeatedCategory>>> getRepeatedCategories({
    QuestionType? type,
    int minCount = defaultMinCount,
  });

  /// Every question of a category with its company, newest interview first.
  /// `NotFoundException` for an unknown category.
  Future<Result<List<CategoryQuestion>>> getCategoryQuestions(int categoryId);
}
