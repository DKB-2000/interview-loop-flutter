import '../../../domain/models/repeated_question.dart';
import '../../../domain/models/weakness_note.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/weakness_note_api_model.dart';
import '../mapping.dart';
import 'weakness_note_repository.dart';

/// [WeaknessNoteRepository] backed by the REST API.
class WeaknessNoteRepositoryRemote implements WeaknessNoteRepository {
  WeaknessNoteRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<List<WeaknessNote>>> getWeaknessNotes() async =>
      mapList(await _apiClient.getWeaknessNotes(), toDomain);

  @override
  Future<Result<void>> setPrepared(int questionId, {required bool prepared}) =>
      _apiClient.putPrepared(
        questionId,
        PreparedRequestApiModel(prepared: prepared),
      );

  /// Maps one item; a blank answer becomes `null`.
  static WeaknessNote toDomain(WeaknessNoteApiModel model) => WeaknessNote(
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
    companyCount: model.companyCount,
    prepared: model.prepared,
  );
}
