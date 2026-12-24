import 'package:json_annotation/json_annotation.dart';

part 'similar_question_api_model.g.dart';

/// `SimilarQuestionsResponse` (`GET /questions/{id}/similar`).
@JsonSerializable(createToJson: false)
class SimilarQuestionsApiModel {
  const SimilarQuestionsApiModel({required this.status, required this.items});

  factory SimilarQuestionsApiModel.fromJson(Map<String, dynamic> json) =>
      _$SimilarQuestionsApiModelFromJson(json);

  /// `PENDING` or `READY`.
  final String status;
  final List<SimilarQuestionApiModel> items;
}

/// One candidate of `SimilarQuestionsResponse`. There is no score field.
@JsonSerializable(createToJson: false)
class SimilarQuestionApiModel {
  const SimilarQuestionApiModel({
    required this.questionId,
    required this.content,
    required this.rating,
    required this.questionType,
    required this.categoryName,
    required this.interviewId,
    required this.round,
    required this.interviewedAt,
    required this.applicationId,
    required this.companyName,
    required this.position,
  });

  factory SimilarQuestionApiModel.fromJson(Map<String, dynamic> json) =>
      _$SimilarQuestionApiModelFromJson(json);

  final int questionId;
  final String content;
  final int rating;
  final String questionType;
  final String categoryName;
  final int interviewId;
  final int round;

  /// `LocalDateTime` without a zone, parsed as local time.
  final DateTime interviewedAt;
  final int applicationId;
  final String companyName;
  final String position;
}
