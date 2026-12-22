import 'question.dart';

/// One category asked at `minCount` or more companies
/// (`GET /repeated-questions`).
class RepeatedCategory {
  const RepeatedCategory({
    required this.categoryId,
    required this.questionType,
    required this.categoryName,
    required this.questionCount,
    required this.companyCount,
    required this.averageRating,
    required this.lastAskedAt,
  });

  final int categoryId;
  final QuestionType questionType;
  final String categoryName;
  final int questionCount;

  /// Distinct company names (re-applying to a company counts once).
  final int companyCount;

  /// Raw mean of the self-ratings.
  final AverageRating averageRating;
  final DateTime lastAskedAt;
}

/// One question in a category, with its interview and company
/// (`GET /repeated-questions/{categoryId}`).
class CategoryQuestion {
  const CategoryQuestion({
    required this.questionId,
    required this.content,
    required this.rating,
    required this.interviewId,
    required this.round,
    required this.interviewedAt,
    required this.applicationId,
    required this.companyName,
    required this.position,
    this.answer,
  });

  final int questionId;
  final String content;

  /// `null` when blank.
  final String? answer;
  final int rating;
  final int interviewId;
  final int round;
  final DateTime interviewedAt;
  final int applicationId;
  final String companyName;
  final String position;
}

/// Summary of a category's questions (12's header).
class CategorySummary {
  const CategorySummary({
    required this.companyCount,
    required this.questionCount,
    required this.averageRating,
  });

  /// Recomputes the summary the way the server does: companies are counted
  /// by distinct `companyName` (decided 2026-12-17). `null` for an empty
  /// list.
  static CategorySummary? fromQuestions(List<CategoryQuestion> questions) {
    if (questions.isEmpty) return null;
    final total = questions.fold(0, (sum, q) => sum + q.rating);
    return CategorySummary(
      companyCount: {for (final q in questions) q.companyName}.length,
      questionCount: questions.length,
      averageRating: AverageRating(total / questions.length),
    );
  }

  final int companyCount;
  final int questionCount;
  final AverageRating averageRating;
}

/// A raw mean self-rating with the display rules of handoff 11: the value is
/// shown with one decimal, half-up, and the label/color come from the raw
/// value rounded half-up to an integer. Both are derived from the raw value
/// (never round twice: 2.46 → "2.5" but label 2).
class AverageRating {
  const AverageRating(this.raw);

  final double raw;

  // Averages of small integers can land just below a .5 boundary in binary
  // floating point (e.g. 49 / 20 = 2.4499999…); the epsilon keeps half-up.
  static const _epsilon = 1e-9;

  /// Tenths, half-up (1.75 → 18).
  int get tenths => (raw * 10 + 0.5 + _epsilon).floor();

  /// "1.8".
  String get display {
    final t = tenths;
    return '${t ~/ 10}.${t % 10}';
  }

  /// Integer rating for the label and color, half-up, clamped to 1–5.
  int get rounded => (raw + 0.5 + _epsilon).floor().clamp(
    QuestionLimits.ratingMin,
    QuestionLimits.ratingMax,
  );
}
