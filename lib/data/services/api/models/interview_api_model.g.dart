// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interview_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InterviewApiModel _$InterviewApiModelFromJson(Map<String, dynamic> json) =>
    InterviewApiModel(
      id: (json['id'] as num).toInt(),
      applicationId: (json['applicationId'] as num).toInt(),
      round: (json['round'] as num).toInt(),
      format: json['format'] as String,
      interviewedAt: DateTime.parse(json['interviewedAt'] as String),
      review: json['review'] as String?,
    );

Map<String, dynamic> _$InterviewRequestApiModelToJson(
  InterviewRequestApiModel instance,
) => <String, dynamic>{
  'round': instance.round,
  'format': instance.format,
  'interviewedAt': instance.interviewedAt,
  'review': instance.review,
};
