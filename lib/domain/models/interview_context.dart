import 'interview.dart';

/// Where a question was asked. `GET /questions/{id}` has no interview or
/// company data, so callers pass this through navigation (handoff 09, API
/// gap 1).
class InterviewContext {
  const InterviewContext({
    required this.applicationId,
    required this.interviewId,
    required this.companyName,
    required this.round,
    required this.interviewedAt,
    this.format,
  });

  final int applicationId;
  final int interviewId;
  final String companyName;
  final int round;
  final DateTime interviewedAt;

  /// Unknown when opened from 12 (its items have no format).
  final InterviewFormat? format;
}
