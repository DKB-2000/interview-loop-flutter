import 'application.dart';
import 'application_query.dart';

/// Client-side input limits for applications.
///
/// [memoMax] mirrors the backend's `@Size(max = 1000)`. The other text
/// fields have no `@Size` on the server, but their columns are the JPA
/// default `VARCHAR(255)`, so longer values would fail in the database.
/// The app caps them at [textMax].
abstract final class ApplicationLimits {
  static const textMax = 255;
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
