// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_response_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PageResponseApiModel<T> _$PageResponseApiModelFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => PageResponseApiModel<T>(
  content: (json['content'] as List<dynamic>).map(fromJsonT).toList(),
  page: (json['page'] as num).toInt(),
  size: (json['size'] as num).toInt(),
  totalElements: (json['totalElements'] as num).toInt(),
  totalPages: (json['totalPages'] as num).toInt(),
  hasNext: json['hasNext'] as bool,
);
