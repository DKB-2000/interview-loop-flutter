import 'package:json_annotation/json_annotation.dart';

part 'question_api_model.g.dart';

/// `QuestionResponse` from the backend. `questionType` stays the raw
/// SCREAMING_SNAKE string; the repository maps it to the domain enum.
@JsonSerializable(createToJson: false)
class QuestionApiModel {
  const QuestionApiModel({
    required this.id,
    required this.interviewId,
    required this.questionType,
    required this.categoryId,
    required this.categoryName,
    required this.content,
    required this.rating,
    this.answer,
  });

  factory QuestionApiModel.fromJson(Map<String, dynamic> json) =>
      _$QuestionApiModelFromJson(json);

  final int id;
  final int interviewId;
  final String questionType;
  final int categoryId;
  final String categoryName;
  final String content;
  final String? answer;
  final int rating;
}

/// Body of `POST /interviews/{interviewId}/questions` and
/// `PUT /questions/{id}`.
@JsonSerializable(createFactory: false, includeIfNull: true)
class QuestionRequestApiModel {
  const QuestionRequestApiModel({
    required this.categoryId,
    required this.content,
    required this.rating,
    this.answer,
  });

  final int categoryId;
  final String content;
  final String? answer;
  final int rating;

  Map<String, dynamic> toJson() => _$QuestionRequestApiModelToJson(this);
}
