import 'question.dart';
import 'repeated_question.dart';

/// One category found among a group's members.
class GroupCategory {
  const GroupCategory({required this.questionType, required this.categoryName});

  final QuestionType questionType;

  /// Minor category name (소분류).
  final String categoryName;
}

/// A group of similarly worded questions (`GET /similar-groups`), shown as
/// a candidate on 11's "비슷한 질문" view (handoff 16 B). Always 2+
/// questions. There is no similarity score, and the UI never shows one
/// (decision 70).
class SimilarGroup {
  const SimilarGroup({
    required this.groupId,
    required this.representativeContent,
    required this.categories,
    required this.questionCount,
    required this.companyCount,
    required this.averageRating,
    required this.lastAskedAt,
  });

  /// The representative question's id. Groups are recomputed on every
  /// request, so an old id can be gone (404).
  final int groupId;
  final String representativeContent;

  /// Distinct categories of the members, most frequent first.
  final List<GroupCategory> categories;
  final int questionCount;

  /// Distinct company names.
  final int companyCount;

  /// Raw mean of the self-ratings; `null` when the server has none.
  final AverageRating? averageRating;
  final DateTime lastAskedAt;

  /// The most frequent category, or `null` when the server sent none.
  GroupCategory? get mainCategory => categories.firstOrNull;

  /// Categories besides [mainCategory] (the "외 {m}개" count).
  int get otherCategoryCount => categories.isEmpty ? 0 : categories.length - 1;
}

/// One question of a group: 12's item plus its category, since members can
/// come from different categories (handoff 16 C).
class SimilarGroupMember {
  const SimilarGroupMember({
    required this.question,
    required this.questionType,
    required this.categoryName,
  });

  /// The question with its interview and company.
  final CategoryQuestion question;
  final QuestionType questionType;

  /// Minor category name (소분류).
  final String categoryName;
}

/// `GET /similar-groups/{groupId}`.
class SimilarGroupDetail {
  const SimilarGroupDetail({required this.group, required this.members});

  final SimilarGroup group;

  /// Newest interview first (server order; never re-sorted).
  final List<SimilarGroupMember> members;
}
