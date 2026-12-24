import '../../../domain/models/app_exception.dart';
import '../../../domain/models/repeated_question.dart';
import '../../../domain/models/similar_group.dart';
import '../../../domain/models/similar_question.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/similar_group_api_model.dart';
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

  @override
  Future<Result<List<SimilarGroup>>> getSimilarGroups() async =>
      mapList(await _apiClient.getSimilarGroups(), groupToDomain);

  @override
  Future<Result<SimilarGroupDetail>> getSimilarGroup(int groupId) async =>
      mapOne(await _apiClient.getSimilarGroup(groupId), groupDetailToDomain);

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

  /// Maps a group summary; the average stays raw (rounded in the UI).
  static SimilarGroup groupToDomain(SimilarGroupApiModel model) => SimilarGroup(
    groupId: model.groupId,
    representativeContent: model.representativeContent,
    categories: model.categories
        .map(
          (c) => GroupCategory(
            questionType: parseQuestionType(c.questionType),
            categoryName: c.categoryName,
          ),
        )
        .toList(growable: false),
    questionCount: model.questionCount,
    companyCount: model.companyCount,
    averageRating: switch (model.averageRating) {
      final raw? => AverageRating(raw),
      null => null,
    },
    lastAskedAt: model.lastAskedAt,
  );

  /// Maps a group with its members (server order).
  static SimilarGroupDetail groupDetailToDomain(
    SimilarGroupDetailApiModel model,
  ) => SimilarGroupDetail(
    group: groupToDomain(model.group),
    members: model.members.map(memberToDomain).toList(growable: false),
  );

  /// Maps one member; a blank answer becomes `null`.
  static SimilarGroupMember memberToDomain(SimilarGroupMemberApiModel model) =>
      SimilarGroupMember(
        question: CategoryQuestion(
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
        ),
        questionType: parseQuestionType(model.questionType),
        categoryName: model.categoryName,
      );
}
