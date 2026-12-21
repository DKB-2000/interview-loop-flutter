import 'package:json_annotation/json_annotation.dart';

part 'application_api_model.g.dart';

/// `ApplicationResponse` from the backend. Enum fields stay as the raw
/// SCREAMING_SNAKE strings; the repository maps them to domain enums.
@JsonSerializable(createToJson: false)
class ApplicationApiModel {
  const ApplicationApiModel({
    required this.id,
    required this.companyName,
    required this.position,
    required this.source,
    required this.stageType,
    required this.result,
    required this.createdAt,
    required this.updatedAt,
    this.jobPostingUrl,
    this.deadline,
    this.appliedAt,
    this.stageName,
    this.memo,
  });

  factory ApplicationApiModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicationApiModelFromJson(json);

  final int id;
  final String companyName;
  final String position;
  final String source;
  final String? jobPostingUrl;
  final DateTime? deadline;
  final DateTime? appliedAt;
  final String stageType;
  final String? stageName;
  final String result;
  final String? memo;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Body of `PATCH /applications/{id}/stage`.
@JsonSerializable(createFactory: false, includeIfNull: true)
class StageUpdateRequestApiModel {
  const StageUpdateRequestApiModel({required this.stageType, this.stageName});

  final String stageType;
  final String? stageName;

  Map<String, dynamic> toJson() => _$StageUpdateRequestApiModelToJson(this);
}

/// Body of `PATCH /applications/{id}/result`.
@JsonSerializable(createFactory: false)
class ResultUpdateRequestApiModel {
  const ResultUpdateRequestApiModel({required this.result});

  final String result;

  Map<String, dynamic> toJson() => _$ResultUpdateRequestApiModelToJson(this);
}

/// Body of `POST /applications`. Dates are `yyyy-MM-dd` strings (`LocalDate`).
@JsonSerializable(createFactory: false, includeIfNull: true)
class ApplicationCreateRequestApiModel {
  const ApplicationCreateRequestApiModel({
    required this.companyName,
    required this.position,
    required this.source,
    required this.stageType,
    this.jobPostingUrl,
    this.deadline,
    this.appliedAt,
    this.stageName,
    this.memo,
  });

  final String companyName;
  final String position;
  final String source;
  final String? jobPostingUrl;
  final String? deadline;
  final String? appliedAt;
  final String stageType;
  final String? stageName;
  final String? memo;

  Map<String, dynamic> toJson() =>
      _$ApplicationCreateRequestApiModelToJson(this);
}

/// Body of `PUT /applications/{id}` (a full replace: `null` clears a field).
@JsonSerializable(createFactory: false, includeIfNull: true)
class ApplicationUpdateRequestApiModel {
  const ApplicationUpdateRequestApiModel({
    required this.companyName,
    required this.position,
    required this.source,
    this.jobPostingUrl,
    this.deadline,
    this.appliedAt,
    this.memo,
  });

  final String companyName;
  final String position;
  final String source;
  final String? jobPostingUrl;
  final String? deadline;
  final String? appliedAt;
  final String? memo;

  Map<String, dynamic> toJson() =>
      _$ApplicationUpdateRequestApiModelToJson(this);
}
