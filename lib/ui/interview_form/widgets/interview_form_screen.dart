import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/interview.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_outcome.dart';
import '../../core/forms/form_view_model.dart';
import '../../core/forms/form_widgets.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../view_models/interview_form_view_model.dart';

/// Screen 08: 면접 추가 / 수정 (handoff 08, batch 4, decisions.md #49,
/// #56–61). Pops with a [FormOutcome]: saved or target missing (404).
/// Cancel pops with `null`. Delete lives on screen 07.
class InterviewFormScreen extends StatefulWidget {
  const InterviewFormScreen({
    super.key,
    required this.viewModel,
    this.companyName,
    this.position,
    this.focusReview = false,
    this.onCreated,
    this.clock = DateTime.now,
  });

  final InterviewFormViewModel viewModel;

  /// For the context line "{companyName} · {position}" (hidden when both
  /// are unknown).
  final String? companyName;
  final String? position;

  /// Create mode: called with the new interview instead of popping (the
  /// caller replaces this route with screen 07).
  final ValueChanged<Interview>? onCreated;

  /// Opened from 07's "후기 쓰기": focus the review field.
  final bool focusReview;

  /// "Today" for the date picker range and the time picker's start hour.
  final DateTime Function() clock;

  @override
  State<InterviewFormScreen> createState() => _InterviewFormScreenState();
}

class _InterviewFormScreenState extends State<InterviewFormScreen> {
  InterviewFormViewModel get _viewModel => widget.viewModel;

  late final _roundController = TextEditingController(
    text: _viewModel.roundText,
  );
  late final _reviewController = TextEditingController(text: _viewModel.review);
  final _roundFocus = FocusNode();
  final _reviewFocus = FocusNode();
  final _keys = {for (final field in InterviewField.values) field: GlobalKey()};

  @override
  void initState() {
    super.initState();
    if (widget.focusReview) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _reviewFocus.requestFocus();
        if (_keys[InterviewField.review]?.currentContext case final context?) {
          Scrollable.ensureVisible(context, alignment: 0.2);
        }
      });
    }
  }

  @override
  void dispose() {
    _roundController.dispose();
    _reviewController.dispose();
    _roundFocus.dispose();
    _reviewFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    await _viewModel.save.execute();
    if (!mounted) return;
    switch (_viewModel.save.result) {
      case Ok(:final value):
        if (widget.onCreated case final onCreated? when !_viewModel.isEdit) {
          onCreated(value);
        } else {
          Navigator.of(context).pop(FormSaved<Interview>(value));
        }
      case Error() when _viewModel.submitError == FormSubmitError.notFound:
        // Create: the application is gone (05 shows its 404 state). Edit:
        // the interview is gone (07 shows its 404 state).
        Navigator.of(context).pop(const FormTargetMissing<Interview>());
      case Error() when _viewModel.submitError == FormSubmitError.failed:
        showFormSnackBar(
          context,
          l10n.saveFailed,
          action: SnackBarAction(label: l10n.retry, onPressed: _save),
        );
      case Error():
        showFormSnackBar(
          context,
          l10n.invalidFieldsSnack(_viewModel.issueCount),
        );
        _revealFirstIssue();
      case null:
        break;
    }
  }

  void _revealFirstIssue() {
    final field = _viewModel.firstFieldWithIssue;
    switch (field) {
      case InterviewField.round:
        _roundFocus.requestFocus();
      case InterviewField.review:
        _reviewFocus.requestFocus();
      case final field?:
        if (_keys[field]?.currentContext case final context?) {
          Scrollable.ensureVisible(
            context,
            alignment: 0.2,
            duration: const Duration(milliseconds: 200),
          );
        }
      case null:
        break;
    }
  }

  void _stepRound({required bool up}) {
    if (up) {
      _viewModel.incrementRound();
    } else {
      _viewModel.decrementRound();
    }
    _roundController.text = _viewModel.roundText;
  }

  Future<void> _pickDate() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    final date = await showFormDatePicker(
      context: context,
      current: _viewModel.date,
      today: widget.clock(),
      helpText: l10n.interviewDatePickerHelp,
    );
    if (date != null) _viewModel.date = date;
  }

  Future<void> _pickTime() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    final current = _viewModel.time;
    final time = await showTimePicker(
      context: context,
      initialTime: current == null
          ? TimeOfDay(hour: widget.clock().hour, minute: 0)
          : TimeOfDay(hour: current.hour, minute: current.minute),
      initialEntryMode: TimePickerEntryMode.dial,
      helpText: l10n.interviewTimePickerHelp,
      cancelText: l10n.cancel,
      confirmText: l10n.confirm,
      // The field and 05/07 show 24-hour "HH:mm" (decisions.md #59).
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time != null) {
      _viewModel.time = (hour: time.hour, minute: time.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final contextLine = joinWithDots([widget.companyName, widget.position]);
    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _viewModel.save]),
      builder: (context, _) {
        final vm = _viewModel;
        final busy = vm.busy;
        String? issue(
          InterviewField field, {
          String? requiredText,
          String? invalidText,
          String? tooSmallText,
          String? tooLongText,
        }) {
          final found = vm.issueFor(field);
          if (found is TooSmallIssue && tooSmallText != null) {
            return tooSmallText;
          }
          return fieldIssueText(
            l10n,
            found,
            requiredText: requiredText,
            invalidText: invalidText,
            tooLongText: tooLongText,
          );
        }

        final date = vm.date;
        final time = vm.time;
        final dateError = issue(
          InterviewField.date,
          requiredText: l10n.interviewDateRequired,
        );
        final timeError = issue(
          InterviewField.time,
          requiredText: l10n.interviewTimeRequired,
        );
        final formatError = issue(
          InterviewField.format,
          requiredText: l10n.formatRequired,
        );

        return FormScaffold(
          title: vm.isEdit ? l10n.interviewEditTitle : l10n.addInterview,
          busy: busy,
          saving: vm.saving,
          canSave: vm.canSave,
          needsDiscardConfirmation: vm.needsDiscardConfirmation,
          onSave: _save,
          fieldSpacing: AppSpacing.xl,
          discardCopy: (
            title: vm.isEdit
                ? l10n.questionDiscardEditTitle
                : l10n.questionDiscardCreateTitle,
            body: l10n.questionDiscardBody,
            keep: vm.isEdit ? l10n.keepModifying : l10n.keepEditing,
            discard: l10n.discard,
          ),
          header: contextLine.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(
                    contextLine,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          children: [
            FormFieldGroup(
              key: _keys[InterviewField.round],
              label: l10n.roundFieldLabel,
              child: _RoundStepper(
                controller: _roundController,
                focusNode: _roundFocus,
                viewModel: vm,
                enabled: !busy,
                errorText: issue(
                  InterviewField.round,
                  requiredText: l10n.roundRequired,
                  invalidText: l10n.roundRequired,
                  tooSmallText: l10n.roundTooSmall,
                ),
                onStep: _stepRound,
              ),
            ),
            FormFieldGroup(
              key: _keys[InterviewField.format],
              label: l10n.formatFieldLabel,
              summary: vm.format?.label(l10n) ?? l10n.notSelected,
              summarySelected: vm.format != null,
              errorText: formatError,
              child: Semantics(
                container: true,
                label: l10n.formatLabel,
                child: SegmentedButton<InterviewFormat>(
                  expandedInsets: EdgeInsets.zero,
                  emptySelectionAllowed: true,
                  selected: {?vm.format},
                  style: formatError == null
                      ? null
                      : SegmentedButton.styleFrom(
                          side: BorderSide(color: theme.colorScheme.error),
                        ),
                  onSelectionChanged: busy
                      ? null
                      : (selection) {
                          // Single choice: tapping the selected segment
                          // keeps it rather than clearing a required field.
                          if (selection.isNotEmpty) {
                            vm.format = selection.first;
                          }
                        },
                  segments: [
                    for (final format in InterviewFormat.values)
                      ButtonSegment(
                        value: format,
                        label: Text(format.label(l10n)),
                      ),
                  ],
                ),
              ),
            ),
            FormFieldGroup(
              label: l10n.interviewedAtFieldLabel,
              // The fields carry their own error lines; the header only
              // turns error.
              headerError: dateError != null || timeError != null,
              child: _DateTimeRow(
                date: PickerField(
                  key: _keys[InterviewField.date],
                  label: l10n.interviewDateLabel,
                  value: date == null
                      ? null
                      : formatDateWithWeekday(date, locale),
                  semanticsValue: date == null
                      ? null
                      : formatDateWithWeekdayForSemantics(date, locale),
                  semanticsLabel: l10n.interviewDateSemanticsLabel,
                  placeholder: l10n.datePlaceholder,
                  prefixIcon: Icons.calendar_today_outlined,
                  isRequired: true,
                  enabled: !busy,
                  errorText: dateError,
                  onTap: _pickDate,
                ),
                time: PickerField(
                  key: _keys[InterviewField.time],
                  label: l10n.interviewTimeLabel,
                  value: time == null
                      ? null
                      : formatClockTime(time.hour, time.minute),
                  semanticsValue: time == null
                      ? null
                      : formatClockTimeForSemantics(time.hour, time.minute),
                  semanticsLabel: l10n.interviewTimeSemanticsLabel,
                  placeholder: l10n.timePlaceholder,
                  prefixIcon: Icons.access_time,
                  isRequired: true,
                  enabled: !busy,
                  errorText: timeError,
                  onTap: _pickTime,
                ),
              ),
            ),
            TextField(
              key: _keys[InterviewField.review],
              controller: _reviewController,
              focusNode: _reviewFocus,
              enabled: !busy,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              minLines: 6,
              maxLines: null,
              maxLength: InterviewLimits.reviewMax,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              buildCounter: buildCharCounter,
              onChanged: (v) => vm.review = v,
              decoration: InputDecoration(
                labelText: l10n.reviewLabel,
                hintText: l10n.reviewHint,
                hintMaxLines: 3,
                alignLabelWithHint: true,
                errorText: issue(
                  InterviewField.review,
                  tooLongText: l10n.reviewTooLong,
                ),
                errorMaxLines: 3,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 면접 차수: − / number field "차" / +, then the suggestion helper or the
/// same-round notice (decisions.md #57).
class _RoundStepper extends StatelessWidget {
  const _RoundStepper({
    required this.controller,
    required this.focusNode,
    required this.viewModel,
    required this.enabled,
    required this.errorText,
    required this.onStep,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final InterviewFormViewModel viewModel;
  final bool enabled;
  final String? errorText;
  final void Function({required bool up}) onStep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = viewModel.sameRoundMatch;
    final suggestedFrom = viewModel.suggestedFrom;
    final round = viewModel.round;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton.outlined(
              onPressed: enabled && viewModel.canDecrementRound
                  ? () => onStep(up: false)
                  : null,
              icon: const Icon(Icons.remove),
              tooltip: l10n.decreaseRound,
            ),
            const SizedBox(width: AppSpacing.xs),
            SizedBox(
              width: AppSizes.roundFieldWidth,
              child: Semantics(
                label: l10n.roundLabel,
                value: round == null ? null : l10n.roundValue(round),
                hint: l10n.requiredHint,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(
                      InterviewLimits.roundMaxDigits,
                    ),
                  ],
                  onChanged: (v) => viewModel.roundText = v,
                  decoration: InputDecoration(
                    suffixText: l10n.roundSuffix,
                    errorText: errorText,
                    errorMaxLines: 3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton.outlined(
              onPressed: enabled && viewModel.canIncrementRound
                  ? () => onStep(up: true)
                  : null,
              icon: const Icon(Icons.add),
              tooltip: l10n.increaseRound,
            ),
          ],
        ),
        if (match != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: _SameRoundNotice(
              text: l10n.sameRoundNotice(
                match.round,
                formatDate(match.interviewedAt),
              ),
            ),
          ),
        ] else if (suggestedFrom != null && !viewModel.isEdit) ...[
          const SizedBox(height: AppSpacing.sm),
          FormInfoLine(
            text: l10n.roundSuggestionHelper(
              suggestedFrom.round,
              formatDate(suggestedFrom.interviewedAt),
            ),
          ),
        ],
      ],
    );
  }
}

/// Neutral, non-blocking notice (decision 40's style).
class _SameRoundNotice extends StatelessWidget {
  const _SameRoundNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: FormInfoLine(icon: Icons.info_outline, text: text),
    );
  }
}

/// Date and time side by side (3 : 2); stacked when the text is scaled up
/// or the window is too narrow.
class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({required this.date, required this.time});

  /// Text scale above which the fields stack (handoff 08 item 3.3).
  static const _stackScale = 1.3;

  /// Minimum width of the time field when side by side.
  static const _minTimeWidth = 128.0;

  final Widget date;
  final Widget time;

  @override
  Widget build(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(1) > _stackScale;
    return LayoutBuilder(
      builder: (context, constraints) {
        final timeWidth = (constraints.maxWidth - AppSpacing.md) * 2 / 5;
        if (scaled || timeWidth < _minTimeWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              date,
              const SizedBox(height: AppSpacing.xl),
              time,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: date),
            const SizedBox(width: AppSpacing.md),
            Expanded(flex: 2, child: time),
          ],
        );
      },
    );
  }
}
