import 'question.dart';

/// Whether the server has computed this question's similarity vector yet
/// (backend `SimilarQuestionsResponse.status`).
enum SimilarStatus {
  /// The vector is not computed yet (just saved or content just edited);
  /// items are empty.
  pending('PENDING'),

  /// Computed; empty items mean no candidates.
  ready('READY');

  const SimilarStatus(this.apiValue);

  /// The backend's JSON value.
  final String apiValue;

  /// Returns the status for [value], or `null` when unknown.
  static SimilarStatus? tryFromApiValue(String value) =>
      values.where((e) => e.apiValue == value).firstOrNull;
}

/// `GET /questions/{id}/similar`: up to 10 candidates, best first. The
/// response has no score, and the UI never shows one (handoff 16,
/// decision 70).
class SimilarQuestions {
  const SimilarQuestions({required this.status, required this.items});

  /// No candidates (also used for 404, handoff 16 "Validation & errors").
  const SimilarQuestions.none()
    : status = SimilarStatus.ready,
      items = const [];

  final SimilarStatus status;

  /// Server order (ranked).
  final List<SimilarQuestion> items;
}

/// One similar-question candidate with where it was asked, so 09 can open
/// it without extra calls.
class SimilarQuestion {
  const SimilarQuestion({
    required this.questionId,
    required this.content,
    required this.rating,
    required this.questionType,
    required this.categoryName,
    required this.interviewId,
    required this.round,
    required this.interviewedAt,
    required this.applicationId,
    required this.companyName,
    required this.position,
  });

  final int questionId;
  final String content;
  final int rating;
  final QuestionType questionType;

  /// Minor category name (소분류).
  final String categoryName;
  final int interviewId;
  final int round;
  final DateTime interviewedAt;
  final int applicationId;
  final String companyName;
  final String position;
}
