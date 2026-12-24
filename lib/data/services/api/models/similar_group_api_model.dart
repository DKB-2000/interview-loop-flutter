import 'package:json_annotation/json_annotation.dart';

part 'similar_group_api_model.g.dart';

/// `SimilarGroupResponse` (`GET /similar-groups`, and `group` of the
/// detail). There is no score field.
@JsonSerializable(createToJson: false)
class SimilarGroupApiModel {
  const SimilarGroupApiModel({
    required this.groupId,
    required this.representativeContent,
    required this.categories,
    required this.questionCount,
    required this.companyCount,
    required this.lastAskedAt,
    this.averageRating,
  });

  factory SimilarGroupApiModel.fromJson(Map<String, dynamic> json) =>
      _$SimilarGroupApiModelFromJson(json);

  /// The representative question's id.
  final int groupId;
  final String representativeContent;

  /// Distinct, most frequent first.
  final List<GroupCategoryApiModel> categories;
  final int questionCount;

  /// Distinct company names.
  final int companyCount;

  /// Raw `avg(rating)`; `null` when there are no ratings.
  final double? averageRating;

  /// `LocalDateTime` without a zone, parsed as local time.
  final DateTime lastAskedAt;
}

/// One `{questionType, categoryName}` of a group.
@JsonSerializable(createToJson: false)
class GroupCategoryApiModel {
  const GroupCategoryApiModel({
    required this.questionType,
    required this.categoryName,
  });

  factory GroupCategoryApiModel.fromJson(Map<String, dynamic> json) =>
      _$GroupCategoryApiModelFromJson(json);

  final String questionType;
  final String categoryName;
}

/// `SimilarGroupDetailResponse` (`GET /similar-groups/{groupId}`).
@JsonSerializable(createToJson: false)
class SimilarGroupDetailApiModel {
  const SimilarGroupDetailApiModel({
    required this.group,
    required this.members,
  });

  factory SimilarGroupDetailApiModel.fromJson(Map<String, dynamic> json) =>
      _$SimilarGroupDetailApiModelFromJson(json);

  final SimilarGroupApiModel group;

  /// Newest interview first.
  final List<SimilarGroupMemberApiModel> members;
}

/// One member of a group.
@JsonSerializable(createToJson: false)
class SimilarGroupMemberApiModel {
  const SimilarGroupMemberApiModel({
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
    this.answer,
  });

  factory SimilarGroupMemberApiModel.fromJson(Map<String, dynamic> json) =>
      _$SimilarGroupMemberApiModelFromJson(json);

  final int questionId;
  final String content;
  final String? answer;
  final int rating;
  final String questionType;
  final String categoryName;
  final int interviewId;
  final int round;

  /// `LocalDateTime` without a zone, parsed as local time.
  final DateTime interviewedAt;
  final int applicationId;
  final String companyName;
  final String position;
}
