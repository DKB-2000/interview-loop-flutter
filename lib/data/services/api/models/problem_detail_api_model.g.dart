// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem_detail_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProblemDetailApiModel _$ProblemDetailApiModelFromJson(
  Map<String, dynamic> json,
) => ProblemDetailApiModel(
  title: json['title'] as String?,
  status: (json['status'] as num?)?.toInt(),
  detail: json['detail'] as String?,
  errors: json['errors'] as Map<String, dynamic>?,
);
