// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'similar_question_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SimilarQuestionsApiModel _$SimilarQuestionsApiModelFromJson(
  Map<String, dynamic> json,
) => SimilarQuestionsApiModel(
  status: json['status'] as String,
  items: (json['items'] as List<dynamic>)
      .map((e) => SimilarQuestionApiModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

SimilarQuestionApiModel _$SimilarQuestionApiModelFromJson(
  Map<String, dynamic> json,
) => SimilarQuestionApiModel(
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
);
