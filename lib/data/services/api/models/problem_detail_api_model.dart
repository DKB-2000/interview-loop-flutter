import 'package:json_annotation/json_annotation.dart';

part 'problem_detail_api_model.g.dart';

/// RFC 9457 ProblemDetail as returned by the backend's error handler.
/// Validation errors add `errors: { field: message }`.
@JsonSerializable(createToJson: false)
class ProblemDetailApiModel {
  const ProblemDetailApiModel({
    this.title,
    this.status,
    this.detail,
    this.errors,
  });

  factory ProblemDetailApiModel.fromJson(Map<String, dynamic> json) =>
      _$ProblemDetailApiModelFromJson(json);

  final String? title;
  final int? status;
  final String? detail;
  final Map<String, dynamic>? errors;
}
