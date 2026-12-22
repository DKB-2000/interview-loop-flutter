/// How an interview was held (backend `InterviewFormat`).
enum InterviewFormat {
  onsite('ONSITE'),
  video('VIDEO'),
  phone('PHONE');

  const InterviewFormat(this.apiValue);

  /// The backend's JSON value.
  final String apiValue;

  /// Returns the format for [value], or `null` when unknown.
  static InterviewFormat? tryFromApiValue(String value) =>
      values.where((e) => e.apiValue == value).firstOrNull;
}

/// Client-side input limits for interviews (backend `@Positive round`,
/// `@Size(max = 2000) review`). [roundMax] / [roundMaxDigits] are an app
/// cap (handoff 08 API gap 2): the server accepts any positive `Integer`.
abstract final class InterviewLimits {
  static const roundMin = 1;
  static const roundMax = 99;
  static const roundMaxDigits = 2;
  static const reviewMax = 2000;
}

/// Interview fields written by the form (08), for both
/// `POST …/interviews` and `PUT …/interviews/{id}`.
class InterviewInput {
  const InterviewInput({
    required this.round,
    required this.format,
    required this.interviewedAt,
    this.review,
  });

  final int round;
  final InterviewFormat format;

  /// Local date-time, sent without a time zone.
  final DateTime interviewedAt;

  /// Sent trimmed; blank is sent as `null`.
  final String? review;
}

/// One interview (면접 기록) that belongs to an application.
class Interview {
  const Interview({
    required this.id,
    required this.applicationId,
    required this.round,
    required this.format,
    required this.interviewedAt,
    this.review,
  });

  final int id;
  final int applicationId;

  /// 1-based interview round (n차 면접).
  final int round;
  final InterviewFormat format;

  /// Local date-time (backend `LocalDateTime`, no time zone).
  final DateTime interviewedAt;
  final String? review;
}
