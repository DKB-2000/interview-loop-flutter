/// Where the user found the job posting (backend `ApplicationSource`).
enum ApplicationSource {
  wanted('WANTED'),
  saramin('SARAMIN'),
  jobkorea('JOBKOREA'),
  jasoseol('JASOSEOL'),
  companySite('COMPANY_SITE'),
  headhunter('HEADHUNTER'),
  etc('ETC');

  const ApplicationSource(this.apiValue);

  /// The backend's JSON value.
  final String apiValue;

  /// Returns the source for [value]; unknown values fall back to [etc].
  static ApplicationSource fromApiValue(String value) =>
      values.where((e) => e.apiValue == value).firstOrNull ?? etc;
}

/// How far an application got (backend `StageType`), in process order.
enum StageType {
  interested('INTERESTED'),
  applied('APPLIED'),
  document('DOCUMENT'),
  test('TEST'),
  assignment('ASSIGNMENT'),
  practicalInterview('PRACTICAL_INTERVIEW'),
  executiveInterview('EXECUTIVE_INTERVIEW'),
  internship('INTERNSHIP'),
  offer('OFFER'),
  other('OTHER');

  const StageType(this.apiValue);

  /// The backend's JSON value.
  final String apiValue;

  /// Returns the stage for [value]; unknown values fall back to [other].
  static StageType fromApiValue(String value) =>
      values.where((e) => e.apiValue == value).firstOrNull ?? other;
}

/// How an application ended (backend `ApplicationResult`).
enum ApplicationResult {
  inProgress('IN_PROGRESS'),
  passed('PASSED'),
  rejected('REJECTED'),
  withdrawn('WITHDRAWN');

  const ApplicationResult(this.apiValue);

  /// The backend's JSON value.
  final String apiValue;

  /// Whether the result is final. A final result locks the stage (the API
  /// answers 409 to a stage change).
  bool get isFinal => this != inProgress;

  /// Returns the result for [value], or `null` when unknown.
  static ApplicationResult? tryFromApiValue(String value) =>
      values.where((e) => e.apiValue == value).firstOrNull;
}

/// One job application (지원 내역).
class Application {
  const Application({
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

  final int id;
  final String companyName;
  final String position;
  final ApplicationSource source;
  final String? jobPostingUrl;

  /// Date only (backend `LocalDate`), local midnight.
  final DateTime? deadline;

  /// Date only (backend `LocalDate`), local midnight.
  final DateTime? appliedAt;
  final StageType stageType;
  final String? stageName;
  final ApplicationResult result;
  final String? memo;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Whether the stage can no longer be changed (mirror of the API's 409 rule).
  bool get isStageLocked => result.isFinal;

  /// The job posting link as an absolute http(s) URI, or `null` when absent
  /// or unusable. A link saved without a scheme gets `https://`.
  Uri? get jobPostingUri => parseJobPostingUri(jobPostingUrl);

  /// Days until the deadline, shown only while the result is in progress and
  /// the deadline is today or later; otherwise `null`. `0` means today.
  int? deadlineDaysLeft(DateTime today) {
    final deadline = this.deadline;
    if (deadline == null || result != ApplicationResult.inProgress) {
      return null;
    }
    final days = _calendarDaysBetween(today, deadline);
    return days < 0 ? null : days;
  }
}

/// The link as it is sent: trimmed, with `https://` prepended when it has
/// no `://` (decisions.md #55). `null` when blank.
String? normalizeJobPostingUrl(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  return text.contains('://') ? text : 'https://$text';
}

/// Whether a job posting link contains whitespace (rejected by the form,
/// decisions.md #55).
bool jobPostingUrlHasWhitespace(String raw) =>
    raw.trim().contains(RegExp(r'\s'));

/// Parses a job posting link as an absolute http(s) URI. A link without a
/// scheme gets `https://`. Returns `null` when [raw] is blank or unusable
/// (contains spaces, or the host has no dot).
Uri? parseJobPostingUri(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty || text.contains(RegExp(r'\s'))) {
    return null;
  }
  final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  if (uri == null || !uri.hasAuthority || !uri.host.contains('.')) return null;
  return uri.isScheme('http') || uri.isScheme('https') ? uri : null;
}

/// Whole calendar days from [from] to [to], ignoring time of day.
int _calendarDaysBetween(DateTime from, DateTime to) {
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  return end.difference(start).inDays;
}
