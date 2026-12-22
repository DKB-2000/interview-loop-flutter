// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryApiModel _$CategoryApiModelFromJson(Map<String, dynamic> json) =>
    CategoryApiModel(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      name: json['name'] as String,
      builtIn: json['builtIn'] as bool,
    );

Map<String, dynamic> _$CategoryCreateRequestApiModelToJson(
  CategoryCreateRequestApiModel instance,
) => <String, dynamic>{'type': instance.type, 'name': instance.name};

Map<String, dynamic> _$CategoryUpdateRequestApiModelToJson(
  CategoryUpdateRequestApiModel instance,
) => <String, dynamic>{'name': instance.name};
