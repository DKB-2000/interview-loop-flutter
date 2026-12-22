import '../../../data/repositories/interview/interview_repository.dart';
import '../../../domain/models/interview.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_view_model.dart';

/// Wall-clock time of day (kept free of Flutter's `TimeOfDay` so the view
/// model has no UI imports).
typedef ClockTime = ({int hour, int minute});

/// Fields of form 08, in display order. Date and time are one server field
/// (`interviewedAt`); its server message is shown under the date.
enum InterviewField implements FormFieldKey {
  round('round'),
  format('format'),
  date('interviewedAt'),
  time(null),
  review('review');

  const InterviewField(this.apiName);

  @override
  final String? apiName;
}

/// View model for screen 08 (면접 추가 / 수정), handoff 08 batch 4
/// (decisions.md #57–61).
///
/// Create defaults: round = max(existing rounds) + 1 (1 for none, empty
/// when the list is unavailable), no format, today's date, no time.
class InterviewFormViewModel extends FormViewModel<InterviewField, Interview> {
  InterviewFormViewModel({
    required this._interviewRepository,
    required this.applicationId,
    this.initial,
    List<Interview>? existingInterviews,
    DateTime Function() clock = DateTime.now,
  }) : _existing = existingInterviews,
       _format = initial?.format,
       _review = initial?.review ?? '' {
    final initial = this.initial;
    if (initial != null) {
      _initialRoundText = '${initial.round}';
      _initialDate = _dateOnly(initial.interviewedAt);
      _initialTime = (
        hour: initial.interviewedAt.hour,
        minute: initial.interviewedAt.minute,
      );
    } else {
      _suggestedFrom = _latestHighestRound(existingInterviews);
      _initialRoundText = switch (existingInterviews) {
        null => '',
        [] => '${InterviewLimits.roundMin}',
        _ =>
          '${(_suggestedFrom!.round + 1).clamp(InterviewLimits.roundMin, InterviewLimits.roundMax)}',
      };
      _initialDate = _dateOnly(clock());
      _initialTime = null;
    }
    _roundText = _initialRoundText;
    _date = _initialDate;
    _time = _initialTime;
    loadExistingInterviews = Command0(_loadExistingInterviews);
  }

  final InterviewRepository _interviewRepository;
  final int applicationId;

  /// The interview being edited, or `null` when creating.
  final Interview? initial;

  /// `GET …/interviews` for the same-round notice in edit mode (07 has no
  /// list). Failure is silent: it only hides the notice.
  late final Command0<void> loadExistingInterviews;

  List<Interview>? _existing;
  Interview? _suggestedFrom;
  late final String _initialRoundText;
  late final DateTime? _initialDate;
  late final ClockTime? _initialTime;
  late String _roundText;
  InterviewFormat? _format;
  DateTime? _date;
  ClockTime? _time;
  String _review;

  String get roundText => _roundText;
  InterviewFormat? get format => _format;

  /// Date only.
  DateTime? get date => _date;
  ClockTime? get time => _time;
  String get review => _review;

  @override
  bool get isEdit => initial != null;

  /// Whether a save is running.
  bool get busy => saving;

  /// The interview the create-mode round was derived from ("지난 면접(2차 ·
  /// 2026.12.14) 다음 차수로 채웠어요"), or `null` when nothing was suggested.
  Interview? get suggestedFrom => _suggestedFrom;

  /// The most recent other interview with the current round, for the
  /// non-blocking same-round notice (decisions.md #57).
  Interview? get sameRoundMatch {
    final round = this.round;
    final existing = _existing;
    if (round == null || existing == null) return null;
    return _latest(
      existing.where((i) => i.round == round && i.id != initial?.id),
    );
  }

  /// The parsed round, or `null` when blank or not a number.
  int? get round => int.tryParse(_roundText.trim());

  bool get canDecrementRound {
    final round = this.round;
    return round != null && round > InterviewLimits.roundMin;
  }

  bool get canIncrementRound {
    final round = this.round;
    return round == null || round < InterviewLimits.roundMax;
  }

  set roundText(String value) =>
      _set(InterviewField.round, () => _roundText = value);
  set format(InterviewFormat? value) =>
      _set(InterviewField.format, () => _format = value);
  set date(DateTime? value) =>
      _set(InterviewField.date, () => _date = _dateOnly(value));
  set time(ClockTime? value) {
    _time = value;
    // The server message for interviewedAt sits under the date; a new time
    // answers it too.
    fieldChanged(InterviewField.date);
  }

  set review(String value) =>
      _set(InterviewField.review, () => _review = value);

  /// "+": empty → 1, else +1 (max 99).
  void incrementRound() {
    final round = this.round;
    roundText =
        '${round == null ? InterviewLimits.roundMin : (round + 1).clamp(InterviewLimits.roundMin, InterviewLimits.roundMax)}';
  }

  /// "−": −1 (min 1).
  void decrementRound() {
    final round = this.round;
    if (round == null) return;
    roundText =
        '${(round - 1).clamp(InterviewLimits.roundMin, InterviewLimits.roundMax)}';
  }

  void _set(InterviewField field, void Function() assign) {
    assign();
    fieldChanged(field);
  }

  @override
  List<InterviewField> get fields => InterviewField.values;

  @override
  FieldIssue? validate(InterviewField field) => switch (field) {
    InterviewField.round => switch (_roundText.trim()) {
      '' => const RequiredIssue(),
      _ when round == null => const InvalidFormatIssue(),
      _ when round! < InterviewLimits.roundMin => const TooSmallIssue(
        InterviewLimits.roundMin,
      ),
      _ => null,
    },
    InterviewField.format => _format == null ? const RequiredIssue() : null,
    InterviewField.date => _date == null ? const RequiredIssue() : null,
    InterviewField.time => _time == null ? const RequiredIssue() : null,
    InterviewField.review => validateText(
      _review,
      required: false,
      max: InterviewLimits.reviewMax,
    ),
  };

  /// Date and time are one item (면접 일시) in the SnackBar count.
  @override
  int get issueCount {
    var count = 0;
    var dateTimeCounted = false;
    for (final field in fields) {
      if (issueFor(field) == null) continue;
      final isDateTime =
          field == InterviewField.date || field == InterviewField.time;
      if (isDateTime) {
        if (dateTimeCounted) continue;
        dateTimeCounted = true;
      }
      count++;
    }
    return count;
  }

  /// Dirty = differs from the initial values; the suggested round and
  /// today's date count as initial (decisions.md #61).
  @override
  bool get isDirty =>
      _roundText.trim() != _initialRoundText ||
      _format != initial?.format ||
      _date != _initialDate ||
      _time != _initialTime ||
      _review.trim() != (initial?.review?.trim() ?? '');

  @override
  Future<Result<Interview>> submit() {
    // Validated: all required values are present.
    final date = _date!;
    final time = _time!;
    final input = InterviewInput(
      round: round!,
      format: _format!,
      // Local wall-clock time, sent without a zone (decisions.md #59).
      interviewedAt: DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
      review: _review,
    );
    final initial = this.initial;
    return initial == null
        ? _interviewRepository.createInterview(applicationId, input)
        : _interviewRepository.updateInterview(
            applicationId,
            initial.id,
            input,
          );
  }

  Future<Result<void>> _loadExistingInterviews() async {
    final result = await _interviewRepository.getInterviews(applicationId);
    switch (result) {
      case Ok(:final value):
        _existing = value;
        notify();
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    loadExistingInterviews.dispose();
    super.dispose();
  }
}

/// The interview with the highest round (ties: the latest), or `null`.
Interview? _latestHighestRound(List<Interview>? interviews) {
  if (interviews == null || interviews.isEmpty) return null;
  final maxRound = interviews.fold(
    0,
    (max, i) => i.round > max ? i.round : max,
  );
  return _latest(interviews.where((i) => i.round == maxRound));
}

/// The latest interview by `interviewedAt`, or `null`.
Interview? _latest(Iterable<Interview> interviews) {
  Interview? latest;
  for (final interview in interviews) {
    if (latest == null ||
        interview.interviewedAt.isAfter(latest.interviewedAt)) {
      latest = interview;
    }
  }
  return latest;
}

DateTime? _dateOnly(DateTime? value) =>
    value == null ? null : DateTime(value.year, value.month, value.day);
