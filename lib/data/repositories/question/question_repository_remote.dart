import '../../../domain/models/app_exception.dart';
import '../../../domain/models/question.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/question_api_model.dart';
import '../mapping.dart';
import 'question_repository.dart';

/// [QuestionRepository] backed by the REST API.
class QuestionRepositoryRemote implements QuestionRepository {
  QuestionRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<List<Question>>> getQuestions(int interviewId) async =>
      mapList(await _apiClient.getQuestions(interviewId), toDomain);

  @override
  Future<Result<Question>> getQuestion(int id) async =>
      mapOne(await _apiClient.getQuestion(id), toDomain);

  @override
  Future<Result<Question>> createQuestion(
    int interviewId,
    QuestionInput input,
  ) async => mapOne(
    await _apiClient.postQuestion(interviewId, _request(input)),
    toDomain,
  );

  @override
  Future<Result<Question>> updateQuestion(int id, QuestionInput input) async =>
      mapOne(await _apiClient.putQuestion(id, _request(input)), toDomain);

  @override
  Future<Result<void>> deleteQuestion(int id) => _apiClient.deleteQuestion(id);

  static QuestionRequestApiModel _request(QuestionInput input) =>
      QuestionRequestApiModel(
        categoryId: input.categoryId,
        content: input.content.trim(),
        answer: trimToNull(input.answer),
        rating: input.rating,
      );

  /// Maps the API model to the domain model. Throws
  /// [UnexpectedResponseException] for an unknown `questionType`.
  static Question toDomain(QuestionApiModel model) => Question(
    id: model.id,
    interviewId: model.interviewId,
    questionType: parseQuestionType(model.questionType),
    categoryId: model.categoryId,
    categoryName: model.categoryName,
    content: model.content,
    answer: blankToNull(model.answer),
    rating: model.rating,
  );
}
