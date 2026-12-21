import '../../domain/models/app_exception.dart';
import '../../domain/models/question.dart';
import '../../utils/result.dart';

// Shared helpers for mapping API results to domain results. Mappers throw
// UnexpectedResponseException for values the app does not know.

/// Maps an `Ok` value with [toDomain]; keeps errors.
Result<D> mapOne<A, D>(Result<A> result, D Function(A) toDomain) {
  switch (result) {
    case Ok(:final value):
      try {
        return Result.ok(toDomain(value));
      } on UnexpectedResponseException catch (e) {
        return Result.error(e);
      }
    case Error(:final error):
      return Result.error(error);
  }
}

/// Maps every item of an `Ok` list with [toDomain]; keeps errors.
Result<List<D>> mapList<A, D>(Result<List<A>> result, D Function(A) toDomain) =>
    mapOne(result, (list) => list.map(toDomain).toList(growable: false));

/// Parses a backend `QuestionType`.
QuestionType parseQuestionType(String value) =>
    QuestionType.tryFromApiValue(value) ??
    (throw UnexpectedResponseException('unknown questionType: $value'));

/// `null` for null or blank text (keeps the original text otherwise).
String? blankToNull(String? value) =>
    value == null || value.trim().isEmpty ? null : value;

/// Trimmed text, or `null` when blank (for request bodies).
String? trimToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
