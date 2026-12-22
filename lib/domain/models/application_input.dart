import 'application.dart';
import 'application_query.dart';

/// Client-side input limits for applications, mirroring the backend's
/// `@Size` rules (`ApplicationCreateRequest` / `ApplicationUpdateRequest`,
/// backend commit 13c5595).
abstract final class ApplicationLimits {
  static const companyNameMax = 100;
  static const positionMax = 100;
  static const stageNameMax = 100;
  static const jobPostingUrlMax = 2000;
  static const memoMax = 1000;
}

/// Basic information of an application, as written by the form (06).
///
/// Used for `POST /applications` (together with a [StageChange]) and
/// `PUT /applications/{id}` (which has no stage fields). Strings are sent
/// trimmed; blank optional strings are sent as `null`.
class ApplicationInput {
  const ApplicationInput({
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
  final ApplicationSource source;
  final String? jobPostingUrl;

  /// Date only.
  final DateTime? deadline;

  /// Date only.
  final DateTime? appliedAt;
  final String? memo;
}
