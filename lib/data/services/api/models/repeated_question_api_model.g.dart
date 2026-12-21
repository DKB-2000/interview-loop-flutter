// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeated_question_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeatedCategoryApiModel _$RepeatedCategoryApiModelFromJson(
  Map<String, dynamic> json,
) => RepeatedCategoryApiModel(
  categoryId: (json['categoryId'] as num).toInt(),
  questionType: json['questionType'] as String,
  categoryName: json['categoryName'] as String,
  questionCount: (json['questionCount'] as num).toInt(),
  companyCount: (json['companyCount'] as num).toInt(),
  averageRating: (json['averageRating'] as num).toDouble(),
  lastAskedAt: DateTime.parse(json['lastAskedAt'] as String),
);

AskedQuestionApiModel _$AskedQuestionApiModelFromJson(
  Map<String, dynamic> json,
) => AskedQuestionApiModel(
  questionId: (json['questionId'] as num).toInt(),
  content: json['content'] as String,
  rating: (json['rating'] as num).toInt(),
  interviewId: (json['interviewId'] as num).toInt(),
  round: (json['round'] as num).toInt(),
  interviewedAt: DateTime.parse(json['interviewedAt'] as String),
  applicationId: (json['applicationId'] as num).toInt(),
  companyName: json['companyName'] as String,
  position: json['position'] as String,
  answer: json['answer'] as String?,
);
