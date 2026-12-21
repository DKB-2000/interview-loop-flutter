import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_exception.dart';
import '../../../domain/models/application.dart';
import '../../../domain/models/application_input.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_outcome.dart';
import '../../core/forms/form_view_model.dart';
import '../../core/forms/form_widgets.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/widgets/choice_sheet.dart';
import '../../core/widgets/info_notice.dart';
import '../view_models/application_form_view_model.dart';

/// Earliest / latest dates offered by the date pickers.
final _firstPickerDate = DateTime(2000);
final _lastPickerDate = DateTime(2100, 12, 31);

/// Screen 06: 지원 내역 추가 / 수정 (no mockup; built from tokens.md and the
/// 05 sheet patterns).
///
/// Calls [onSaved] with the server's application after a successful save
/// (the caller decides where to go), and pops with [FormTargetMissing] when
/// the application was deleted elsewhere (404 on edit).
class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({
    super.key,
    required this.viewModel,
    required this.onSaved,
  });

  final ApplicationFormViewModel viewModel;
  final ValueChanged<Application> onSaved;

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  ApplicationFormViewModel get _viewModel => widget.viewModel;

  final _scrollController = ScrollController();
  late final _controllers = <ApplicationField, TextEditingController>{
    ApplicationField.companyName: TextEditingController(
      text: _viewModel.companyName,
    ),
    ApplicationField.position: TextEditingController(text: _viewModel.position),
    ApplicationField.jobPostingUrl: TextEditingController(
      text: _viewModel.jobPostingUrl,
    ),
    ApplicationField.stageName: TextEditingController(
      text: _viewModel.stageName,
    ),
    ApplicationField.memo: TextEditingController(text: _viewModel.memo),
  };
  late final _focusNodes = {
    for (final field in _controllers.keys) field: FocusNode(),
  };
  final _pickerKeys = {
    for (final field in ApplicationField.values) field: GlobalKey(),
  };

  @override
  void dispose() {
    _scrollController.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    await _viewModel.save.execute();
    if (!mounted) return;
    switch (_viewModel.save.result) {
      case Ok(:final value):
        widget.onSaved(value);
      case Error() when _viewModel.submitError == FormSubmitError.notFound:
        Navigator.of(context).pop(const FormTargetMissing<Application>());
      case Error() when _viewModel.submitError == FormSubmitError.failed:
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      case Error():
        _revealFirstIssue();
      case null:
        break;
    }
  }

  /// Moves focus (text fields) or scrolls (pickers) to the first invalid
  /// field.
  void _revealFirstIssue() {
    final field = _viewModel.firstFieldWithIssue;
    if (field == null) return;
    if (_focusNodes[field] case final node?) {
      node.requestFocus();
      return;
    }
    if (_pickerKeys[field]?.currentContext case final context?) {
      Scrollable.ensureVisible(
        context,
        alignment: 0.2,
        duration: const Duration(milliseconds: 200),
      );
    }
  }

  Future<void> _pickSource() async {
    final l10n = AppLocalizations.of(context);
    final current = _viewModel.source;
    final index = await showChoiceSheet(
      context: context,
      title: l10n.sourceLabel,
      options: [for (final s in ApplicationSource.values) s.label(l10n)],
      selectedIndex: current?.index ?? -1,
    );
    if (index != null) _viewModel.source = ApplicationSource.values[index];
  }

  Future<void> _pickStage() async {
    final l10n = AppLocalizations.of(context);
    final index = await showChoiceSheet(
      context: context,
      title: l10n.stageFieldLabel,
      options: [for (final s in StageType.values) s.label(l10n)],
      selectedIndex: _viewModel.stageType.index,
    );
    if (index != null) _viewModel.stageType = StageType.values[index];
  }

  Future<DateTime?> _pickDate(DateTime? current, String helpText) {
    final initial = current ?? DateUtils.dateOnly(DateTime.now());
    return showDatePicker(
      context: context,
      initialDate: initial.isBefore(_firstPickerDate)
          ? _firstPickerDate
          : initial,
      firstDate: _firstPickerDate,
      lastDate: _lastPickerDate,
      helpText: helpText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _viewModel.save]),
      builder: (context, _) {
        final vm = _viewModel;
        final busy = vm.saving;
        final banner = switch (vm.submitError) {
          FormSubmitError.failed => FormErrorBanner(
            messages: vm.unmappedServerMessages.isNotEmpty
                ? vm.unmappedServerMessages
                : [
                    if (vm.save.result case Error(error: ValidationException()))
                      l10n.formCheckInput
                    else
                      l10n.saveFailedInline,
                  ],
          ),
          _ => null,
        };
        String? issue(
          ApplicationField field, {
          String? requiredText,
          String? invalidText,
        }) => fieldIssueText(
          l10n,
          vm.issueFor(field),
          requiredText: requiredText,
          invalidText: invalidText,
        );

        return FormScaffold(
          title: vm.isEdit ? l10n.editApplication : l10n.applicationCreateTitle,
          busy: busy,
          saving: busy,
          canSave: vm.canSave,
          needsDiscardConfirmation: vm.needsDiscardConfirmation,
          onSave: _save,
          scrollController: _scrollController,
          banner: banner,
          children: [
            _textField(
              ApplicationField.companyName,
              label: l10n.companyNameLabel,
              error: issue(
                ApplicationField.companyName,
                requiredText: l10n.companyNameRequired,
              ),
              enabled: !busy,
              autofocus: !vm.isEdit,
              action: TextInputAction.next,
              onChanged: (v) => vm.companyName = v,
            ),
            _textField(
              ApplicationField.position,
              label: l10n.positionLabel,
              helper: l10n.positionHelper,
              error: issue(
                ApplicationField.position,
                requiredText: l10n.positionRequired,
              ),
              enabled: !busy,
              onChanged: (v) => vm.position = v,
            ),
            PickerField(
              key: _pickerKeys[ApplicationField.source],
              label: l10n.sourceLabel,
              value: vm.source?.label(l10n),
              icon: Icons.arrow_drop_down,
              enabled: !busy,
              errorText: issue(
                ApplicationField.source,
                requiredText: l10n.sourceRequired,
              ),
              onTap: _pickSource,
            ),
            _textField(
              ApplicationField.jobPostingUrl,
              label: l10n.jobPostingUrlLabel,
              helper: l10n.jobPostingUrlHelper,
              error: issue(
                ApplicationField.jobPostingUrl,
                invalidText: l10n.jobPostingUrlInvalid,
              ),
              enabled: !busy,
              keyboardType: TextInputType.url,
              autocorrect: false,
              onChanged: (v) => vm.jobPostingUrl = v,
            ),
            _dateField(
              ApplicationField.appliedAt,
              label: l10n.appliedAtFieldLabel,
              value: vm.appliedAt,
              enabled: !busy,
              onPick: () async {
                final date = await _pickDate(
                  vm.appliedAt,
                  l10n.appliedAtPickerHelp,
                );
                if (date != null) vm.appliedAt = date;
              },
              onClear: () => vm.appliedAt = null,
            ),
            _dateField(
              ApplicationField.deadline,
              label: l10n.deadlineFieldLabel,
              value: vm.deadline,
              enabled: !busy,
              onPick: () async {
                final date = await _pickDate(
                  vm.deadline,
                  l10n.deadlinePickerHelp,
                );
                if (date != null) vm.deadline = date;
              },
              onClear: () => vm.deadline = null,
            ),
            if (vm.showsStage) ...[
              PickerField(
                key: _pickerKeys[ApplicationField.stageType],
                label: l10n.stageFieldLabel,
                value: vm.stageType.label(l10n),
                icon: Icons.arrow_drop_down,
                enabled: !busy,
                errorText: issue(
                  ApplicationField.stageType,
                  requiredText: l10n.stageRequired,
                ),
                onTap: _pickStage,
              ),
              _textField(
                ApplicationField.stageName,
                label: l10n.stageNameLabel,
                helper: l10n.stageNameHelper,
                error: issue(ApplicationField.stageName),
                enabled: !busy,
                onChanged: (v) => vm.stageName = v,
              ),
            ],
            _textField(
              ApplicationField.memo,
              label: l10n.memoFieldLabel,
              error: issue(ApplicationField.memo),
              enabled: !busy,
              maxLength: ApplicationLimits.memoMax,
              multiline: true,
              onChanged: (v) => vm.memo = v,
            ),
            if (vm.isEdit)
              InfoNotice(icon: Icons.info_outline, text: l10n.editStageNotice),
          ],
        );
      },
    );
  }

  Widget _textField(
    ApplicationField field, {
    required String label,
    required String? error,
    required bool enabled,
    required ValueChanged<String> onChanged,
    String? helper,
    bool autofocus = false,
    TextInputAction? action,
    TextInputType? keyboardType,
    bool autocorrect = true,
    int maxLength = ApplicationLimits.textMax,
    bool multiline = false,
  }) {
    return TextField(
      controller: _controllers[field],
      focusNode: _focusNodes[field],
      enabled: enabled,
      autofocus: autofocus,
      autocorrect: autocorrect,
      keyboardType: multiline ? TextInputType.multiline : keyboardType,
      textInputAction: multiline
          ? TextInputAction.newline
          : action ?? TextInputAction.done,
      minLines: multiline ? 4 : 1,
      maxLines: multiline ? 10 : 1,
      // Long single-line fields are capped silently; multi-line fields show
      // the counter.
      maxLength: multiline ? maxLength : null,
      inputFormatters: multiline
          ? null
          : [LengthLimitingTextInputFormatter(maxLength)],
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 3,
        errorText: error,
        errorMaxLines: 3,
        alignLabelWithHint: multiline,
      ),
    );
  }

  Widget _dateField(
    ApplicationField field, {
    required String label,
    required DateTime? value,
    required bool enabled,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    return PickerField(
      key: _pickerKeys[field],
      label: label,
      value: value == null ? null : formatDate(value),
      icon: Icons.calendar_today_outlined,
      enabled: enabled,
      onTap: onPick,
      onClear: onClear,
    );
  }
}
