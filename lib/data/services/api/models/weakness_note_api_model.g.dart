// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weakness_note_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeaknessNoteApiModel _$WeaknessNoteApiModelFromJson(
  Map<String, dynamic> json,
) => WeaknessNoteApiModel(
  questionId: (json['questionId'] as num).toInt(),
  content: json['content'] as String,
  rating: (json['rating'] as num).toInt(),
  interviewId: (json['interviewId'] as num).toInt(),
  round: (json['round'] as num).toInt(),
  interviewedAt: DateTime.parse(json['interviewedAt'] as String),
  applicationId: (json['applicationId'] as num).toInt(),
  companyName: json['companyName'] as String,
  position: json['position'] as String,
  companyCount: (json['companyCount'] as num).toInt(),
  prepared: json['prepared'] as bool,
  answer: json['answer'] as String?,
);

Map<String, dynamic> _$PreparedRequestApiModelToJson(
  PreparedRequestApiModel instance,
) => <String, dynamic>{'prepared': instance.prepared};
