import '../../../domain/models/question.dart';
import '../../../domain/models/repeated_question.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/repeated_question_api_model.dart';
import '../mapping.dart';
import 'repeated_question_repository.dart';

/// [RepeatedQuestionRepository] backed by the REST API.
class RepeatedQuestionRepositoryRemote implements RepeatedQuestionRepository {
  RepeatedQuestionRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<List<RepeatedCategory>>> getRepeatedCategories({
    QuestionType? type,
    int minCount = RepeatedQuestionRepository.defaultMinCount,
  }) async => mapList(
    await _apiClient.getRepeatedCategories(
      type: type?.apiValue,
      minCount: minCount,
    ),
    categoryToDomain,
  );

  @override
  Future<Result<List<CategoryQuestion>>> getCategoryQuestions(
    int categoryId,
  ) async => mapList(
    await _apiClient.getCategoryQuestions(categoryId),
    questionToDomain,
  );

  /// Maps a list item; the average stays raw (rounded in the UI).
  static RepeatedCategory categoryToDomain(RepeatedCategoryApiModel model) =>
      RepeatedCategory(
        categoryId: model.categoryId,
        questionType: parseQuestionType(model.questionType),
        categoryName: model.categoryName,
        questionCount: model.questionCount,
        companyCount: model.companyCount,
        averageRating: AverageRating(model.averageRating),
        lastAskedAt: model.lastAskedAt,
      );

  /// Maps a detail item.
  static CategoryQuestion questionToDomain(AskedQuestionApiModel model) =>
      CategoryQuestion(
        questionId: model.questionId,
        content: model.content,
        answer: blankToNull(model.answer),
        rating: model.rating,
        interviewId: model.interviewId,
        round: model.round,
        interviewedAt: model.interviewedAt,
        applicationId: model.applicationId,
        companyName: model.companyName,
        position: model.position,
      );
}
