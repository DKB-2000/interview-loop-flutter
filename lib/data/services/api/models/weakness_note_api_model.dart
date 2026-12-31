import 'package:json_annotation/json_annotation.dart';

part 'weakness_note_api_model.g.dart';

/// Item of `GET /weakness-notes` (planned 2026-12-31, not in the backend
/// yet).
@JsonSerializable(createToJson: false)
class WeaknessNoteApiModel {
  const WeaknessNoteApiModel({
    required this.questionId,
    required this.content,
    required this.rating,
    required this.interviewId,
    required this.round,
    required this.interviewedAt,
    required this.applicationId,
    required this.companyName,
    required this.position,
    required this.companyCount,
    required this.prepared,
    this.answer,
  });

  factory WeaknessNoteApiModel.fromJson(Map<String, dynamic> json) =>
      _$WeaknessNoteApiModelFromJson(json);

  final int questionId;
  final String content;
  final String? answer;
  final int rating;
  final int interviewId;
  final int round;

  /// `LocalDateTime` without a zone, parsed as local time.
  final DateTime interviewedAt;
  final int applicationId;
  final String companyName;
  final String position;

  /// Distinct companies in the question's similar group; 1 without a group.
  final int companyCount;
  final bool prepared;
}

/// Body of `PUT /questions/{id}/prepared`.
@JsonSerializable(createFactory: false)
class PreparedRequestApiModel {
  const PreparedRequestApiModel({required this.prepared});

  final bool prepared;

  Map<String, dynamic> toJson() => _$PreparedRequestApiModelToJson(this);
}
