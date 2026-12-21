// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuestionApiModel _$QuestionApiModelFromJson(Map<String, dynamic> json) =>
    QuestionApiModel(
      id: (json['id'] as num).toInt(),
      interviewId: (json['interviewId'] as num).toInt(),
      questionType: json['questionType'] as String,
      categoryId: (json['categoryId'] as num).toInt(),
      categoryName: json['categoryName'] as String,
      content: json['content'] as String,
      rating: (json['rating'] as num).toInt(),
      answer: json['answer'] as String?,
    );

Map<String, dynamic> _$QuestionRequestApiModelToJson(
  QuestionRequestApiModel instance,
) => <String, dynamic>{
  'categoryId': instance.categoryId,
  'content': instance.content,
  'answer': instance.answer,
  'rating': instance.rating,
};
