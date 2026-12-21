import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_exception.dart';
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

final _firstPickerDate = DateTime(2000);
final _lastPickerDate = DateTime(2100, 12, 31);

/// Screen 08: 면접 추가 / 수정 (no mockup; built from tokens.md and the 05
/// patterns). Pops with a [FormOutcome]: saved or target missing (404).
/// Cancel pops with `null`. Delete lives on screen 07 (handoff 07).
class InterviewFormScreen extends StatefulWidget {
  const InterviewFormScreen({
    super.key,
    required this.viewModel,
    this.focusReview = false,
    this.onCreated,
  });

  final InterviewFormViewModel viewModel;

  /// Create mode: called with the new interview instead of popping (the
  /// caller replaces this route with screen 07).
  final ValueChanged<Interview>? onCreated;

  /// Opened from 07's "후기 쓰기": focus the review field.
  final bool focusReview;

  @override
  State<InterviewFormScreen> createState() => _InterviewFormScreenState();
}

class _InterviewFormScreenState extends State<InterviewFormScreen> {
  InterviewFormViewModel get _viewModel => widget.viewModel;

  final _scrollController = ScrollController();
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
    _scrollController.dispose();
    _roundController.dispose();
    _reviewController.dispose();
    _roundFocus.dispose();
    _reviewFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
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
        Navigator.of(context).pop(const FormTargetMissing<Interview>());
      case Error() when _viewModel.submitError == FormSubmitError.failed:
        await _scrollToTop();
      case Error():
        _revealFirstIssue();
      case null:
        break;
    }
  }

  Future<void> _scrollToTop() => _scrollController.animateTo(
    0,
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOut,
  );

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

  Future<void> _pickDate() async {
    final l10n = AppLocalizations.of(context);
    final initial = _viewModel.date ?? DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(_firstPickerDate)
          ? _firstPickerDate
          : initial,
      firstDate: _firstPickerDate,
      lastDate: _lastPickerDate,
      helpText: l10n.interviewDatePickerHelp,
    );
    if (date != null) _viewModel.date = date;
  }

  Future<void> _pickTime() async {
    final l10n = AppLocalizations.of(context);
    final current = _viewModel.time;
    final time = await showTimePicker(
      context: context,
      initialTime: current == null
          ? TimeOfDay(hour: TimeOfDay.now().hour, minute: 0)
          : TimeOfDay(hour: current.hour, minute: current.minute),
      helpText: l10n.interviewTimePickerHelp,
    );
    if (time != null) {
      _viewModel.time = (hour: time.hour, minute: time.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _viewModel.save]),
      builder: (context, _) {
        final vm = _viewModel;
        final busy = vm.busy;
        final List<String>? bannerMessages = switch (vm.submitError) {
          FormSubmitError.failed =>
            vm.unmappedServerMessages.isNotEmpty
                ? vm.unmappedServerMessages
                : [
                    if (vm.save.result case Error(error: ValidationException()))
                      l10n.formCheckInput
                    else
                      l10n.saveFailedInline,
                  ],
          _ => null,
        };
        String? issue(
          InterviewField field, {
          String? requiredText,
          String? invalidText,
        }) => fieldIssueText(
          l10n,
          vm.issueFor(field),
          requiredText: requiredText,
          invalidText: invalidText,
        );
        final date = vm.date;
        final time = vm.time;

        return FormScaffold(
          title: vm.isEdit ? l10n.interviewEditTitle : l10n.addInterview,
          busy: busy,
          saving: vm.saving,
          canSave: vm.canSave,
          needsDiscardConfirmation: vm.needsDiscardConfirmation,
          onSave: _save,
          scrollController: _scrollController,
          banner: bannerMessages == null
              ? null
              : FormErrorBanner(messages: bannerMessages),
          children: [
            TextField(
              key: _keys[InterviewField.round],
              controller: _roundController,
              focusNode: _roundFocus,
              enabled: !busy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(
                  InterviewLimits.roundMaxDigits,
                ),
              ],
              onChanged: (v) => vm.roundText = v,
              decoration: InputDecoration(
                labelText: l10n.roundLabel,
                suffixText: l10n.roundSuffix,
                errorText: issue(
                  InterviewField.round,
                  requiredText: l10n.roundRequired,
                  invalidText: l10n.roundInvalid,
                ),
                errorMaxLines: 3,
              ),
            ),
            LabeledFormControl(
              key: _keys[InterviewField.format],
              label: l10n.formatLabel,
              errorText: issue(
                InterviewField.format,
                requiredText: l10n.formatRequired,
              ),
              child: SegmentedButton<InterviewFormat>(
                expandedInsets: EdgeInsets.zero,
                emptySelectionAllowed: true,
                selected: {?vm.format},
                onSelectionChanged: busy
                    ? null
                    : (selection) {
                        // Single choice: tapping the selected segment keeps
                        // it rather than clearing a required field.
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
            LabeledFormControl(
              label: l10n.interviewedAtLabel,
              child: _DateTimeRow(
                date: PickerField(
                  key: _keys[InterviewField.date],
                  label: l10n.interviewDateLabel,
                  value: date == null
                      ? null
                      : formatDateWithWeekday(date, locale),
                  icon: Icons.calendar_today_outlined,
                  enabled: !busy,
                  errorText: issue(
                    InterviewField.date,
                    requiredText: l10n.interviewDateRequired,
                  ),
                  onTap: _pickDate,
                ),
                time: PickerField(
                  key: _keys[InterviewField.time],
                  label: l10n.interviewTimeLabel,
                  value: time == null
                      ? null
                      : formatClockTime(time.hour, time.minute),
                  icon: Icons.access_time,
                  enabled: !busy,
                  errorText: issue(
                    InterviewField.time,
                    requiredText: l10n.interviewTimeRequired,
                  ),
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
              minLines: 5,
              maxLines: 12,
              maxLength: InterviewLimits.reviewMax,
              onChanged: (v) => vm.review = v,
              decoration: InputDecoration(
                labelText: l10n.reviewLabel,
                helperText: l10n.reviewHelper,
                helperMaxLines: 3,
                alignLabelWithHint: true,
                errorText: issue(InterviewField.review),
                errorMaxLines: 3,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Date and time side by side; stacked when the window is narrow or the
/// text is scaled up enough that two fields would be cramped.
class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({required this.date, required this.time});

  /// Text scale above which the fields stack.
  static const _stackScale = 1.3;

  /// Minimum width of one field when side by side.
  static const _minFieldWidth = 160.0;

  final Widget date;
  final Widget time;

  @override
  Widget build(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(1) > _stackScale;
    return LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - AppSpacing.md) / 2;
        if (scaled || half < _minFieldWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              date,
              const SizedBox(height: AppSpacing.lg),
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
