// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'similar_group_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SimilarGroupApiModel _$SimilarGroupApiModelFromJson(
  Map<String, dynamic> json,
) => SimilarGroupApiModel(
  groupId: (json['groupId'] as num).toInt(),
  representativeContent: json['representativeContent'] as String,
  categories: (json['categories'] as List<dynamic>)
      .map((e) => GroupCategoryApiModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  questionCount: (json['questionCount'] as num).toInt(),
  companyCount: (json['companyCount'] as num).toInt(),
  lastAskedAt: DateTime.parse(json['lastAskedAt'] as String),
  averageRating: (json['averageRating'] as num?)?.toDouble(),
);

GroupCategoryApiModel _$GroupCategoryApiModelFromJson(
  Map<String, dynamic> json,
) => GroupCategoryApiModel(
  questionType: json['questionType'] as String,
  categoryName: json['categoryName'] as String,
);

SimilarGroupDetailApiModel _$SimilarGroupDetailApiModelFromJson(
  Map<String, dynamic> json,
) => SimilarGroupDetailApiModel(
  group: SimilarGroupApiModel.fromJson(json['group'] as Map<String, dynamic>),
  members: (json['members'] as List<dynamic>)
      .map(
        (e) => SimilarGroupMemberApiModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

SimilarGroupMemberApiModel _$SimilarGroupMemberApiModelFromJson(
  Map<String, dynamic> json,
) => SimilarGroupMemberApiModel(
  questionId: (json['questionId'] as num).toInt(),
  content: json['content'] as String,
  rating: (json['rating'] as num).toInt(),
  questionType: json['questionType'] as String,
  categoryName: json['categoryName'] as String,
  interviewId: (json['interviewId'] as num).toInt(),
  round: (json['round'] as num).toInt(),
  interviewedAt: DateTime.parse(json['interviewedAt'] as String),
  applicationId: (json['applicationId'] as num).toInt(),
  companyName: json['companyName'] as String,
  position: json['position'] as String,
  answer: json['answer'] as String?,
);
