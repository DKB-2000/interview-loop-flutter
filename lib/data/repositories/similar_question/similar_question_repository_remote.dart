import '../../../domain/models/app_exception.dart';
import '../../../domain/models/similar_question.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/similar_question_api_model.dart';
import '../mapping.dart';
import 'similar_question_repository.dart';

/// [SimilarQuestionRepository] backed by the REST API.
class SimilarQuestionRepositoryRemote implements SimilarQuestionRepository {
  SimilarQuestionRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<SimilarQuestions>> getSimilarQuestions(int questionId) async =>
      mapOne(await _apiClient.getSimilarQuestions(questionId), toDomain);

  /// Maps the response; an unknown status or question type is an
  /// `UnexpectedResponseException`.
  static SimilarQuestions toDomain(SimilarQuestionsApiModel model) =>
      SimilarQuestions(
        status:
            SimilarStatus.tryFromApiValue(model.status) ??
            (throw UnexpectedResponseException(
              'unknown similar status: ${model.status}',
            )),
        items: model.items.map(itemToDomain).toList(growable: false),
      );

  /// Maps one candidate.
  static SimilarQuestion itemToDomain(SimilarQuestionApiModel model) =>
      SimilarQuestion(
        questionId: model.questionId,
        content: model.content,
        rating: model.rating,
        questionType: parseQuestionType(model.questionType),
        categoryName: model.categoryName,
        interviewId: model.interviewId,
        round: model.round,
        interviewedAt: model.interviewedAt,
        applicationId: model.applicationId,
        companyName: model.companyName,
        position: model.position,
      );
}
