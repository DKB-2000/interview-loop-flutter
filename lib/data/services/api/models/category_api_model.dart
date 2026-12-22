import 'package:json_annotation/json_annotation.dart';

part 'category_api_model.g.dart';

/// `CategoryResponse` from the backend.
@JsonSerializable(createToJson: false)
class CategoryApiModel {
  const CategoryApiModel({
    required this.id,
    required this.type,
    required this.name,
    required this.builtIn,
  });

  factory CategoryApiModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryApiModelFromJson(json);

  final int id;
  final String type;
  final String name;
  final bool builtIn;
}

/// Body of `POST /categories`.
@JsonSerializable(createFactory: false)
class CategoryCreateRequestApiModel {
  const CategoryCreateRequestApiModel({required this.type, required this.name});

  final String type;
  final String name;

  Map<String, dynamic> toJson() => _$CategoryCreateRequestApiModelToJson(this);
}

/// Body of `PUT /categories/{id}`.
@JsonSerializable(createFactory: false)
class CategoryUpdateRequestApiModel {
  const CategoryUpdateRequestApiModel({required this.name});

  final String name;

  Map<String, dynamic> toJson() => _$CategoryUpdateRequestApiModelToJson(this);
}
