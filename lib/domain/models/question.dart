/// Major question type (backend `QuestionType`, 대분류). Fixed enum.
enum QuestionType {
  personality('PERSONALITY'),
  job('JOB'),
  etc('ETC');

  const QuestionType(this.apiValue);

  /// The backend's JSON value.
  final String apiValue;

  /// Returns the type for [value], or `null` when unknown.
  static QuestionType? tryFromApiValue(String value) =>
      values.where((e) => e.apiValue == value).firstOrNull;
}

/// Client-side input limits for questions (backend `QuestionCreateRequest`).
abstract final class QuestionLimits {
  static const contentMax = 500;
  static const answerMax = 3000;
  static const ratingMin = 1;
  static const ratingMax = 5;
}

/// One recorded interview question (질문 기록).
class Question {
  const Question({
    required this.id,
    required this.interviewId,
    required this.questionType,
    required this.categoryId,
    required this.categoryName,
    required this.content,
    required this.rating,
    this.answer,
  });

  final int id;
  final int interviewId;

  /// Major type of the question's category.
  final QuestionType questionType;
  final int categoryId;

  /// Minor category name (소분류).
  final String categoryName;
  final String content;

  /// `null` when blank.
  final String? answer;

  /// Self-rating 1–5.
  final int rating;
}

/// Fields written by form 10, for both `POST /interviews/{id}/questions` and
/// `PUT /questions/{id}`.
class QuestionInput {
  const QuestionInput({
    required this.categoryId,
    required this.content,
    required this.rating,
    this.answer,
  });

  final int categoryId;

  /// Sent trimmed.
  final String content;

  /// Sent trimmed; blank is sent as `null`.
  final String? answer;
  final int rating;
}
