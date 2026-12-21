import 'package:json_annotation/json_annotation.dart';

part 'repeated_question_api_model.g.dart';

/// `RepeatedCategoryResponse` (`GET /repeated-questions`).
@JsonSerializable(createToJson: false)
class RepeatedCategoryApiModel {
  const RepeatedCategoryApiModel({
    required this.categoryId,
    required this.questionType,
    required this.categoryName,
    required this.questionCount,
    required this.companyCount,
    required this.averageRating,
    required this.lastAskedAt,
  });

  factory RepeatedCategoryApiModel.fromJson(Map<String, dynamic> json) =>
      _$RepeatedCategoryApiModelFromJson(json);

  final int categoryId;
  final String questionType;
  final String categoryName;
  final int questionCount;

  /// Distinct company names.
  final int companyCount;

  /// Raw `avg(rating)`; the app rounds it for display.
  final double averageRating;

  /// `LocalDateTime` without a zone, parsed as local time.
  final DateTime lastAskedAt;
}

/// `AskedQuestionResponse` (`GET /repeated-questions/{categoryId}`).
@JsonSerializable(createToJson: false)
class AskedQuestionApiModel {
  const AskedQuestionApiModel({
    required this.questionId,
    required this.content,
    required this.rating,
    required this.interviewId,
    required this.round,
    required this.interviewedAt,
    required this.applicationId,
    required this.companyName,
    required this.position,
    this.answer,
  });

  factory AskedQuestionApiModel.fromJson(Map<String, dynamic> json) =>
      _$AskedQuestionApiModelFromJson(json);

  final int questionId;
  final String content;
  final String? answer;
  final int rating;
  final int interviewId;
  final int round;
  final DateTime interviewedAt;
  final int applicationId;
  final String companyName;
  final String position;
}
