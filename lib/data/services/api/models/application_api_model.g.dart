// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApplicationApiModel _$ApplicationApiModelFromJson(Map<String, dynamic> json) =>
    ApplicationApiModel(
      id: (json['id'] as num).toInt(),
      companyName: json['companyName'] as String,
      position: json['position'] as String,
      source: json['source'] as String,
      stageType: json['stageType'] as String,
      result: json['result'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      jobPostingUrl: json['jobPostingUrl'] as String?,
      deadline: json['deadline'] == null
          ? null
          : DateTime.parse(json['deadline'] as String),
      appliedAt: json['appliedAt'] == null
          ? null
          : DateTime.parse(json['appliedAt'] as String),
      stageName: json['stageName'] as String?,
      memo: json['memo'] as String?,
    );

Map<String, dynamic> _$StageUpdateRequestApiModelToJson(
  StageUpdateRequestApiModel instance,
) => <String, dynamic>{
  'stageType': instance.stageType,
  'stageName': instance.stageName,
};

Map<String, dynamic> _$ResultUpdateRequestApiModelToJson(
  ResultUpdateRequestApiModel instance,
) => <String, dynamic>{'result': instance.result};

Map<String, dynamic> _$ApplicationCreateRequestApiModelToJson(
  ApplicationCreateRequestApiModel instance,
) => <String, dynamic>{
  'companyName': instance.companyName,
  'position': instance.position,
  'source': instance.source,
  'jobPostingUrl': instance.jobPostingUrl,
  'deadline': instance.deadline,
  'appliedAt': instance.appliedAt,
  'stageType': instance.stageType,
  'stageName': instance.stageName,
  'memo': instance.memo,
};

Map<String, dynamic> _$ApplicationUpdateRequestApiModelToJson(
  ApplicationUpdateRequestApiModel instance,
) => <String, dynamic>{
  'companyName': instance.companyName,
  'position': instance.position,
  'source': instance.source,
  'jobPostingUrl': instance.jobPostingUrl,
  'deadline': instance.deadline,
  'appliedAt': instance.appliedAt,
  'memo': instance.memo,
};
