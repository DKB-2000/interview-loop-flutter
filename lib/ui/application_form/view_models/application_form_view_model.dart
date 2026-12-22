import '../../../data/repositories/application/application_repository.dart';
import '../../../domain/models/application.dart';
import '../../../domain/models/application_input.dart';
import '../../../domain/models/application_query.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_view_model.dart';

/// Fields of form 06, in display order (handoff 06 Layout 2.1–2.9). Names
/// equal the request body fields, so ProblemDetail `errors.<field>` lands
/// on the right field.
enum ApplicationField implements FormFieldKey {
  companyName,
  position,
  source,
  stageType,
  stageName,
  appliedAt,
  deadline,
  jobPostingUrl,
  memo;

  @override
  String get apiName => name;
}

/// View model for screen 06 (지원 내역 추가 / 수정).
///
/// Create mode (`initial == null`) sends `POST /applications` with the stage
/// fields; edit mode sends `PUT /applications/{id}` without them and shows
/// the stage read-only (decisions.md #53). Stage and result change on 05.
class ApplicationFormViewModel
    extends FormViewModel<ApplicationField, Application> {
  ApplicationFormViewModel({required this._applicationRepository, this.initial})
    : _companyName = initial?.companyName ?? '',
      _position = initial?.position ?? '',
      _source = initial?.source,
      _jobPostingUrl = initial?.jobPostingUrl ?? '',
      _appliedAt = initial?.appliedAt,
      _deadline = initial?.deadline,
      _stageType = initial?.stageType ?? defaultStage,
      _stageName = initial?.stageName ?? '',
      _memo = initial?.memo ?? '';

  /// Stage preselected for a new application: most new records are
  /// applications just sent (decisions.md #50, open question 06-1).
  static const defaultStage = StageType.applied;

  final ApplicationRepository _applicationRepository;

  /// The application being edited, or `null` when creating.
  final Application? initial;

  String _companyName;
  String _position;
  ApplicationSource? _source;
  String _jobPostingUrl;
  DateTime? _appliedAt;
  DateTime? _deadline;
  StageType _stageType;
  String _stageName;
  String _memo;

  String get companyName => _companyName;
  String get position => _position;
  ApplicationSource? get source => _source;
  String get jobPostingUrl => _jobPostingUrl;
  DateTime? get appliedAt => _appliedAt;
  DateTime? get deadline => _deadline;
  StageType get stageType => _stageType;
  String get stageName => _stageName;
  String get memo => _memo;

  @override
  bool get isEdit => initial != null;

  /// Whether the editable stage fields are shown (create only).
  bool get showsStage => !isEdit;

  set companyName(String value) =>
      _set(ApplicationField.companyName, () => _companyName = value);
  set position(String value) =>
      _set(ApplicationField.position, () => _position = value);
  set source(ApplicationSource? value) =>
      _set(ApplicationField.source, () => _source = value);
  set jobPostingUrl(String value) =>
      _set(ApplicationField.jobPostingUrl, () => _jobPostingUrl = value);
  set appliedAt(DateTime? value) =>
      _set(ApplicationField.appliedAt, () => _appliedAt = _dateOnly(value));
  set deadline(DateTime? value) =>
      _set(ApplicationField.deadline, () => _deadline = _dateOnly(value));
  set stageType(StageType value) =>
      _set(ApplicationField.stageType, () => _stageType = value);
  set stageName(String value) =>
      _set(ApplicationField.stageName, () => _stageName = value);
  set memo(String value) => _set(ApplicationField.memo, () => _memo = value);

  void _set(ApplicationField field, void Function() assign) {
    assign();
    fieldChanged(field);
  }

  @override
  List<ApplicationField> get fields => [
    for (final field in ApplicationField.values)
      if (showsStage ||
          (field != ApplicationField.stageType &&
              field != ApplicationField.stageName))
        field,
  ];

  @override
  FieldIssue? validate(ApplicationField field) => switch (field) {
    ApplicationField.companyName => validateText(
      _companyName,
      required: true,
      max: ApplicationLimits.companyNameMax,
    ),
    ApplicationField.position => validateText(
      _position,
      required: true,
      max: ApplicationLimits.positionMax,
    ),
    ApplicationField.source => _source == null ? const RequiredIssue() : null,
    ApplicationField.stageType => null, // Always has a value.
    ApplicationField.stageName => validateText(
      _stageName,
      required: false,
      max: ApplicationLimits.stageNameMax,
    ),
    ApplicationField.appliedAt || ApplicationField.deadline => null,
    ApplicationField.jobPostingUrl => _validateUrl(),
    ApplicationField.memo => validateText(
      _memo,
      required: false,
      max: ApplicationLimits.memoMax,
    ),
  };

  /// Whitespace inside is rejected; the limit applies after `https://` is
  /// prepended, because that is what the server stores (decisions.md #55).
  FieldIssue? _validateUrl() {
    if (jobPostingUrlHasWhitespace(_jobPostingUrl)) {
      return const InvalidFormatIssue();
    }
    final normalized = normalizeJobPostingUrl(_jobPostingUrl);
    if (normalized != null &&
        normalized.length > ApplicationLimits.jobPostingUrlMax) {
      return const TooLongIssue(ApplicationLimits.jobPostingUrlMax);
    }
    return null;
  }

  /// Dirty = differs from the initial values; create's default stage counts
  /// as initial (decisions.md #61). Text is compared trimmed.
  @override
  bool get isDirty {
    final initial = this.initial;
    return _companyName.trim() != (initial?.companyName.trim() ?? '') ||
        _position.trim() != (initial?.position.trim() ?? '') ||
        _source != initial?.source ||
        _jobPostingUrl.trim() != (initial?.jobPostingUrl?.trim() ?? '') ||
        _appliedAt != initial?.appliedAt ||
        _deadline != initial?.deadline ||
        _memo.trim() != (initial?.memo?.trim() ?? '') ||
        (showsStage &&
            (_stageType != defaultStage || _stageName.trim().isNotEmpty));
  }

  @override
  Future<Result<Application>> submit() {
    final input = ApplicationInput(
      companyName: _companyName,
      position: _position,
      // Validated: not null here.
      source: _source!,
      jobPostingUrl: normalizeJobPostingUrl(_jobPostingUrl),
      appliedAt: _appliedAt,
      deadline: _deadline,
      memo: _memo,
    );
    final initial = this.initial;
    return initial == null
        ? _applicationRepository.createApplication(
            input,
            stage: StageChange(stageType: _stageType, stageName: _stageName),
          )
        : _applicationRepository.updateApplication(initial.id, input);
  }
}

DateTime? _dateOnly(DateTime? value) =>
    value == null ? null : DateTime(value.year, value.month, value.day);
