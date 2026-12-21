import 'package:json_annotation/json_annotation.dart';

part 'page_response_api_model.g.dart';

/// Backend `PageResponse<T>`. `page` starts at 0.
@JsonSerializable(genericArgumentFactories: true, createToJson: false)
class PageResponseApiModel<T> {
  const PageResponseApiModel({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.hasNext,
  });

  factory PageResponseApiModel.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$PageResponseApiModelFromJson(json, fromJsonT);

  final List<T> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool hasNext;
}
