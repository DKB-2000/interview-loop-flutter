import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/application.dart';
import '../../../domain/models/application_input.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_outcome.dart';
import '../../core/forms/form_view_model.dart';
import '../../core/forms/form_widgets.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/choice_sheet.dart';
import '../view_models/application_form_view_model.dart';

/// Screen 06: 지원 내역 추가 / 수정 (handoff 06, batch 4, decisions.md
/// #49–56, #61).
///
/// Calls [onSaved] with the server's application after a successful save
/// (create: the caller replaces this route with 05; edit: it pops), and
/// pops with [FormTargetMissing] when the application was deleted
/// elsewhere (404 on edit).
class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({
    super.key,
    required this.viewModel,
    required this.onSaved,
    this.clock = DateTime.now,
  });

  final ApplicationFormViewModel viewModel;
  final ValueChanged<Application> onSaved;

  /// "Today" for the date pickers.
  final DateTime Function() clock;

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  ApplicationFormViewModel get _viewModel => widget.viewModel;

  late final _controllers = <ApplicationField, TextEditingController>{
    ApplicationField.companyName: TextEditingController(
      text: _viewModel.companyName,
    ),
    ApplicationField.position: TextEditingController(text: _viewModel.position),
    ApplicationField.stageName: TextEditingController(
      text: _viewModel.stageName,
    ),
    ApplicationField.jobPostingUrl: TextEditingController(
      text: _viewModel.jobPostingUrl,
    ),
    ApplicationField.memo: TextEditingController(text: _viewModel.memo),
  };
  late final _focusNodes = {
    for (final field in _controllers.keys) field: FocusNode(),
  };
  final _keys = {
    for (final field in ApplicationField.values) field: GlobalKey(),
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    await _viewModel.save.execute();
    if (!mounted) return;
    switch (_viewModel.save.result) {
      case Ok(:final value):
        widget.onSaved(value);
      case Error() when _viewModel.submitError == FormSubmitError.notFound:
        Navigator.of(context).pop(const FormTargetMissing<Application>());
      case Error() when _viewModel.submitError == FormSubmitError.failed:
        // Network / 5xx / 400 without known field errors: never show the
        // ProblemDetail detail.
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

  /// Focuses (text fields) or scrolls to (other controls) the first invalid
  /// field.
  void _revealFirstIssue() {
    final field = _viewModel.firstFieldWithIssue;
    if (field == null) return;
    if (_focusNodes[field] case final node?) {
      node.requestFocus();
      return;
    }
    if (_keys[field]?.currentContext case final context?) {
      Scrollable.ensureVisible(
        context,
        alignment: 0.2,
        duration: const Duration(milliseconds: 200),
      );
    }
  }

  Future<void> _pickStage() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    final index = await showChoiceSheet(
      context: context,
      title: l10n.stageFieldLabel,
      options: [for (final s in StageType.values) s.label(l10n)],
      selectedIndex: _viewModel.stageType.index,
      showCloseButton: true,
    );
    if (index != null) _viewModel.stageType = StageType.values[index];
  }

  Future<void> _pickDate(ApplicationField field) async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    final applied = field == ApplicationField.appliedAt;
    final date = await showFormDatePicker(
      context: context,
      current: applied ? _viewModel.appliedAt : _viewModel.deadline,
      today: widget.clock(),
      helpText: applied ? l10n.appliedAtPickerHelp : l10n.deadlinePickerHelp,
    );
    if (date == null) return;
    if (applied) {
      _viewModel.appliedAt = date;
    } else {
      _viewModel.deadline = date;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _viewModel.save]),
      builder: (context, _) {
        final vm = _viewModel;
        final busy = vm.saving;
        String? issue(
          ApplicationField field, {
          String? requiredText,
          String? tooLongText,
          String? invalidText,
        }) => fieldIssueText(
          l10n,
          vm.issueFor(field),
          requiredText: requiredText,
          tooLongText: tooLongText,
          invalidText: invalidText,
        );

        return FormScaffold(
          title: vm.isEdit ? l10n.editApplication : l10n.applicationCreateTitle,
          busy: busy,
          saving: busy,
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
          children: [
            _textField(
              ApplicationField.companyName,
              label: l10n.companyNameLabel,
              hint: l10n.companyNameHint,
              error: issue(
                ApplicationField.companyName,
                requiredText: l10n.companyNameRequired,
                tooLongText: l10n.companyNameTooLong,
              ),
              enabled: !busy,
              autofocus: !vm.isEdit,
              action: TextInputAction.next,
              onChanged: (v) => vm.companyName = v,
            ),
            _textField(
              ApplicationField.position,
              label: l10n.positionLabel,
              hint: l10n.positionHint,
              error: issue(
                ApplicationField.position,
                requiredText: l10n.positionRequired,
                tooLongText: l10n.positionTooLong,
              ),
              enabled: !busy,
              action: TextInputAction.done,
              onChanged: (v) => vm.position = v,
            ),
            _SourceChips(
              key: _keys[ApplicationField.source],
              selected: vm.source,
              enabled: !busy,
              errorText: issue(
                ApplicationField.source,
                requiredText: l10n.sourceRequired,
              ),
              onSelected: (source) => vm.source = source,
            ),
            if (vm.showsStage) ...[
              Column(
                key: _keys[ApplicationField.stageType],
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PickerField(
                    label: l10n.stageFormLabel,
                    value: vm.stageType.label(l10n),
                    suffixIcon: Icons.arrow_drop_down,
                    isRequired: true,
                    enabled: !busy,
                    errorText: issue(
                      ApplicationField.stageType,
                      requiredText: l10n.stageRequired,
                    ),
                    onTap: _pickStage,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FormInfoLine(
                    icon: Icons.info_outline,
                    text: l10n.stageResultInfo,
                  ),
                ],
              ),
              _textField(
                ApplicationField.stageName,
                label: l10n.stageNameLabel,
                helper: l10n.stageNameHelper,
                error: issue(
                  ApplicationField.stageName,
                  tooLongText: l10n.stageNameTooLong,
                ),
                enabled: !busy,
                action: TextInputAction.done,
                counterMax: ApplicationLimits.stageNameMax,
                onChanged: (v) => vm.stageName = v,
              ),
            ] else
              _StageBox(application: vm.initial!),
            _dateField(
              ApplicationField.appliedAt,
              label: l10n.appliedAtFieldLabel,
              clearTooltip: l10n.clearAppliedAt,
              value: vm.appliedAt,
              enabled: !busy,
              onClear: () => vm.appliedAt = null,
            ),
            _dateField(
              ApplicationField.deadline,
              label: l10n.deadlineFieldLabel,
              clearTooltip: l10n.clearDeadline,
              value: vm.deadline,
              enabled: !busy,
              onClear: () => vm.deadline = null,
            ),
            _textField(
              ApplicationField.jobPostingUrl,
              label: l10n.jobPostingUrlLabel,
              hint: l10n.jobPostingUrlHint,
              helper: l10n.jobPostingUrlHelper,
              prefixIcon: Icons.link,
              error: issue(
                ApplicationField.jobPostingUrl,
                invalidText: l10n.jobPostingUrlInvalid,
                tooLongText: l10n.jobPostingUrlTooLong,
              ),
              enabled: !busy,
              keyboardType: TextInputType.url,
              autocorrect: false,
              action: TextInputAction.next,
              onChanged: (v) => vm.jobPostingUrl = v,
            ),
            _textField(
              ApplicationField.memo,
              label: l10n.memoFieldLabel,
              error: issue(
                ApplicationField.memo,
                tooLongText: l10n.memoTooLong,
              ),
              enabled: !busy,
              counterMax: ApplicationLimits.memoMax,
              multiline: true,
              onChanged: (v) => vm.memo = v,
            ),
          ],
        );
      },
    );
  }

  /// Text fields never block typing past a limit (`maxLengthEnforcement:
  /// none`); the error (and the counter, where shown) explains it.
  Widget _textField(
    ApplicationField field, {
    required String label,
    required String? error,
    required bool enabled,
    required ValueChanged<String> onChanged,
    String? hint,
    String? helper,
    IconData? prefixIcon,
    bool autofocus = false,
    TextInputAction? action,
    TextInputType? keyboardType,
    bool autocorrect = true,
    int? counterMax,
    bool multiline = false,
  }) {
    return TextField(
      key: _keys[field],
      controller: _controllers[field],
      focusNode: _focusNodes[field],
      enabled: enabled,
      autofocus: autofocus,
      autocorrect: autocorrect,
      keyboardType: multiline ? TextInputType.multiline : keyboardType,
      textInputAction: multiline
          ? TextInputAction.newline
          : action ?? TextInputAction.done,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? null : 1,
      maxLength: counterMax,
      maxLengthEnforcement: MaxLengthEnforcement.none,
      buildCounter: counterMax == null ? null : buildCharCounter,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        helperMaxLines: 3,
        errorText: error,
        errorMaxLines: 3,
        alignLabelWithHint: multiline,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      ),
    );
  }

  Widget _dateField(
    ApplicationField field, {
    required String label,
    required String clearTooltip,
    required DateTime? value,
    required bool enabled,
    required VoidCallback onClear,
  }) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return PickerField(
      key: _keys[field],
      label: label,
      value: value == null ? null : formatDateWithWeekday(value, locale),
      semanticsValue: value == null
          ? l10n.notSelected
          : formatDateWithWeekdayForSemantics(value, locale),
      placeholder: l10n.datePlaceholder,
      prefixIcon: Icons.calendar_today_outlined,
      enabled: enabled,
      onTap: () => _pickDate(field),
      onClear: onClear,
      clearTooltip: clearTooltip,
    );
  }
}

/// 지원 경로 *: seven single-select chips, no preselection
/// (decisions.md #52).
class _SourceChips extends StatelessWidget {
  const _SourceChips({
    super.key,
    required this.selected,
    required this.enabled,
    required this.errorText,
    required this.onSelected,
  });

  final ApplicationSource? selected;
  final bool enabled;
  final String? errorText;
  final ValueChanged<ApplicationSource> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final selected = this.selected;
    final error = errorText != null;
    return FormFieldGroup(
      label: l10n.sourceFieldLabel,
      summary: selected?.label(l10n) ?? l10n.notSelected,
      summarySelected: selected != null,
      errorText: errorText,
      child: Semantics(
        container: true,
        label: l10n.sourceLabel,
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final source in ApplicationSource.values)
              ChoiceChip(
                label: Text(source.label(l10n)),
                selected: selected == source,
                side: error && selected != source
                    ? BorderSide(color: scheme.error)
                    : null,
                // Tapping the selected chip keeps it (required field).
                onSelected: enabled ? (_) => onSelected(source) : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// Edit mode: the stage as a read-only box with the info or lock note
/// (decisions.md #53). Not a control; one merged semantics node.
class _StageBox extends StatelessWidget {
  const _StageBox({required this.application});

  final Application application;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stage = application.stageType.label(l10n);
    final stageName = application.stageName?.trim();
    final hasName = stageName != null && stageName.isNotEmpty;
    final locked = application.result.isFinal;
    final note = locked
        ? l10n.editStageLockedNotice(application.result.label(l10n))
        : l10n.editStageNotice;
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Semantics(
      container: true,
      label: l10n.stageBoxSemantics(
        hasName ? '$stage $stageName' : stage,
        note,
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.stageFieldLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.md,
                horizontal: AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stage,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  if (hasName)
                    Text(
                      stageName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        locked ? Icons.lock_outline : Icons.info_outline,
                        size: AppIconSize.inBadge,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(note, style: secondary)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
