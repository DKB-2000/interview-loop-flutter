import '../../../data/repositories/interview/interview_repository.dart';
import '../../../domain/models/interview.dart';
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

/// View model for screen 08 (면접 추가 / 수정).
class InterviewFormViewModel extends FormViewModel<InterviewField, Interview> {
  InterviewFormViewModel({
    required this._interviewRepository,
    required this.applicationId,
    this.initial,
    int suggestedRound = InterviewLimits.roundMin,
  }) : _initialRoundText = '${initial?.round ?? suggestedRound}',
       _format = initial?.format,
       _date = _dateOnly(initial?.interviewedAt),
       _time = initial == null
           ? null
           : (
               hour: initial.interviewedAt.hour,
               minute: initial.interviewedAt.minute,
             ),
       _review = initial?.review ?? '' {
    _roundText = _initialRoundText;
  }

  final InterviewRepository _interviewRepository;
  final int applicationId;

  /// The interview being edited, or `null` when creating.
  final Interview? initial;

  final String _initialRoundText;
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

  void _set(InterviewField field, void Function() assign) {
    assign();
    fieldChanged(field);
  }

  /// The parsed round, or `null` when blank or not a number.
  int? get round => int.tryParse(_roundText.trim());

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

  @override
  bool get isDirty {
    final initial = this.initial;
    final initialTime = initial == null
        ? null
        : (
            hour: initial.interviewedAt.hour,
            minute: initial.interviewedAt.minute,
          );
    return _roundText.trim() != _initialRoundText ||
        _format != initial?.format ||
        _date != _dateOnly(initial?.interviewedAt) ||
        _time != initialTime ||
        _review.trim() != (initial?.review?.trim() ?? '');
  }

  @override
  Future<Result<Interview>> submit() {
    // Validated: all required values are present.
    final date = _date!;
    final time = _time!;
    final input = InterviewInput(
      round: round!,
      format: _format!,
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
}

DateTime? _dateOnly(DateTime? value) =>
    value == null ? null : DateTime(value.year, value.month, value.day);
