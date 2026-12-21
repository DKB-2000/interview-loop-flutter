import 'package:json_annotation/json_annotation.dart';

part 'interview_api_model.g.dart';

/// `InterviewResponse` from the backend.
@JsonSerializable(createToJson: false)
class InterviewApiModel {
  const InterviewApiModel({
    required this.id,
    required this.applicationId,
    required this.round,
    required this.format,
    required this.interviewedAt,
    this.review,
  });

  factory InterviewApiModel.fromJson(Map<String, dynamic> json) =>
      _$InterviewApiModelFromJson(json);

  final int id;
  final int applicationId;
  final int round;
  final String format;

  /// `LocalDateTime` without a zone, parsed as local time.
  final DateTime interviewedAt;
  final String? review;
}

/// Body of `POST …/interviews` and `PUT …/interviews/{id}`.
/// `interviewedAt` is a `yyyy-MM-ddTHH:mm:ss` string (`LocalDateTime`).
@JsonSerializable(createFactory: false, includeIfNull: true)
class InterviewRequestApiModel {
  const InterviewRequestApiModel({
    required this.round,
    required this.format,
    required this.interviewedAt,
    this.review,
  });

  final int round;
  final String format;
  final String interviewedAt;
  final String? review;

  Map<String, dynamic> toJson() => _$InterviewRequestApiModelToJson(this);
}
