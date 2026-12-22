import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../theme/dimens.dart';
import 'form_view_model.dart';

// Building blocks for the full-screen create/edit forms (06, 08, 10). The
// three forms behave the same (decisions.md #49): full-screen dialog with
// 저장 in the app bar, server validation strings on the fields, a
// "확인이 필요한 항목이 {n}개 있어요." SnackBar, and a discard dialog only when
// dirty.

/// Copy of the leave-without-saving dialog.
typedef DiscardCopy = ({
  String title,
  String body,
  String keep,
  String discard,
});

/// Turns a [FieldIssue] into the text shown under a field.
///
/// [requiredText] and [invalidText] are per field ("회사명을 입력해 주세요.");
/// [tooLongText] replaces the generic length message when given.
/// Server messages are shown as they are.
String? fieldIssueText(
  AppLocalizations l10n,
  FieldIssue? issue, {
  String? requiredText,
  String? invalidText,
  String? tooLongText,
  String? missingText,
}) => switch (issue) {
  null => null,
  RequiredIssue() => requiredText,
  TooLongIssue(:final max) => tooLongText ?? l10n.fieldTooLong(max),
  MissingReferenceIssue() => missingText,
  TooSmallIssue(:final min) => l10n.fieldTooSmall(min),
  InvalidFormatIssue() => invalidText,
  ServerIssue(:final message) => message,
};

/// Full-screen form frame: close button, title, 저장 (with progress), an
/// optional error banner, and a scrollable body that stays above the
/// keyboard. Asks before discarding unsaved changes on back / close.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    super.key,
    required this.title,
    required this.busy,
    required this.saving,
    required this.canSave,
    required this.needsDiscardConfirmation,
    required this.onSave,
    required this.children,
    this.scrollController,
    this.banner,
    this.header,
    this.actions = const [],
    this.fieldSpacing = AppSpacing.lg,
    this.discardCopy,
  });

  final String title;

  /// Whether any request runs (blocks closing and inputs).
  final bool busy;

  /// Whether the save request runs (shows the progress in 저장).
  final bool saving;
  final bool canSave;
  final bool needsDiscardConfirmation;
  final VoidCallback onSave;
  final List<Widget> children;
  final ScrollController? scrollController;

  /// Form-level error, shown above the fields.
  final Widget? banner;

  /// Shown above the banner and fields without field spacing (e.g. a
  /// context line).
  final Widget? header;

  /// Extra app bar actions before 저장 (e.g. delete).
  final List<Widget> actions;

  /// Gap between [children].
  final double fieldSpacing;

  /// Discard dialog copy; the shared default when `null`.
  final DiscardCopy? discardCopy;

  Future<void> _onPopBlocked(BuildContext context) async {
    if (busy) return;
    final navigator = Navigator.of(context);
    if (await showDiscardChangesDialog(context, copy: discardCopy)) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope<Object?>(
      canPop: !busy && !needsDiscardConfirmation,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onPopBlocked(context);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: busy ? null : () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close),
            tooltip: l10n.close,
          ),
          title: Text(title),
          actions: [
            ...actions,
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: TextButton(
                onPressed: canSave ? onSave : null,
                child: saving
                    ? Semantics(
                        label: l10n.saving,
                        child: const SizedBox.square(
                          dimension: AppIconSize.inButton,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : Text(l10n.save),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          controller: scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.sm,
            AppSpacing.screenMargin,
            AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?header,
                  if (banner case final banner?) ...[
                    banner,
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) SizedBox(height: fieldSpacing),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks whether to leave without saving. Returns `true` to leave.
Future<bool> showDiscardChangesDialog(
  BuildContext context, {
  DiscardCopy? copy,
}) async {
  final l10n = AppLocalizations.of(context);
  final text =
      copy ??
      (
        title: l10n.discardDialogTitle,
        body: l10n.discardDialogBody,
        keep: l10n.keepEditing,
        discard: l10n.discardAndLeave,
      );
  final leave = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(text.title),
      content: Text(text.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(text.keep),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(text.discard),
        ),
      ],
    ),
  );
  return leave ?? false;
}

/// First date the form date pickers offer (handoff 06 "Date picker
/// settings"). A picker range only, not a validation rule.
final formPickerFirstDate = DateTime(2020);

/// Years after today the form date pickers offer.
const formPickerYearsAhead = 2;

/// `showDatePicker` with the forms' range: 2020-01-01 … today + 2 years,
/// widened to include [current] so an old record never throws
/// (decisions.md #54).
Future<DateTime?> showFormDatePicker({
  required BuildContext context,
  required DateTime? current,
  required DateTime today,
  required String helpText,
}) {
  final l10n = AppLocalizations.of(context);
  final day = DateUtils.dateOnly(today);
  final value = current == null ? null : DateUtils.dateOnly(current);
  final defaultLast = DateTime(
    day.year + formPickerYearsAhead,
    day.month,
    day.day,
  );
  final first = value != null && value.isBefore(formPickerFirstDate)
      ? value
      : formPickerFirstDate;
  final last = value != null && value.isAfter(defaultLast)
      ? value
      : defaultLast;
  var initial = value ?? day;
  if (initial.isBefore(first)) initial = first;
  if (initial.isAfter(last)) initial = last;
  return showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: first,
    lastDate: last,
    initialEntryMode: DatePickerEntryMode.calendar,
    helpText: helpText,
    cancelText: l10n.cancel,
    confirmText: l10n.confirm,
  );
}

/// Shows [message] in a SnackBar, replacing the current one.
void showFormSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action));
}

/// "{n} / {max}" counter for `TextField.buildCounter` (thousands separator
/// from 1,000); turns `error` past the limit. Read as "{max}자 중 {n}자".
Widget buildCharCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) {
  final l10n = AppLocalizations.of(context);
  final max = maxLength ?? 0;
  final theme = Theme.of(context);
  return Semantics(
    label: l10n.charCounterSemantics(currentLength, max),
    excludeSemantics: true,
    child: Text(
      l10n.charCounter(currentLength, max),
      style: theme.textTheme.bodySmall?.copyWith(
        color: currentLength > max
            ? theme.colorScheme.error
            : theme.colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// A form group around a non-text control: `titleSmall` header (error
/// colored when invalid) with an optional summary of the current choice on
/// the right, the control, and an error line below (handoff 10 "카테고리 *",
/// 06 "지원 경로 *", 08 "면접 형식 *").
class FormFieldGroup extends StatelessWidget {
  const FormFieldGroup({
    super.key,
    required this.label,
    required this.child,
    this.summary,
    this.summarySelected = false,
    this.errorText,
    this.headerError = false,
    this.isRequired = true,
  });

  final String label;
  final Widget child;

  /// Colors the header `error` without an error line (the fields inside
  /// show their own, e.g. 08's date and time).
  final bool headerError;

  /// Current choice ("선택 안 함" when none); hidden when `null`.
  final String? summary;
  final bool summarySelected;
  final String? errorText;

  /// Adds the semantics hint "필수".
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final errorText = this.errorText;
    final summary = this.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          hint: isRequired ? l10n.requiredHint : null,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: errorText == null && !headerError
                      ? null
                      : scheme.error,
                ),
              ),
              if (summary != null)
                Text(
                  summary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: summarySelected
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
        if (errorText != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              top: AppSpacing.xs,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            ),
          ),
      ],
    );
  }
}

/// Icon (16) + `bodySmall` onSurfaceVariant line under a field (06's
/// "결과는 ‘진행 중’으로 시작해요…", 08's round helper).
class FormInfoLine extends StatelessWidget {
  const FormInfoLine({super.key, required this.text, this.icon});

  final String text;

  /// Leading icon; none when `null`.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final icon = this.icon;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          ExcludeSemantics(
            child: Icon(icon, size: AppIconSize.inBadge, color: color),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// A read-only outlined field that opens a picker (sheet, date or time)
/// instead of the keyboard. Announced as one button "{label}, {value}"
/// with the hint "변경"; an optional clear button stays a separate control.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.prefixIcon,
    this.suffixIcon,
    this.placeholder,
    this.semanticsLabel,
    this.semanticsValue,
    this.isRequired = false,
    this.enabled = true,
    this.errorText,
    this.helperText,
    this.onClear,
    this.clearTooltip,
  });

  /// Field label (with " *" when required).
  final String label;

  /// Display text, or `null` when nothing is chosen.
  final String? value;
  final VoidCallback onTap;
  final IconData? prefixIcon;

  /// Decorative trailing icon (e.g. `arrow_drop_down`), replaced by the
  /// clear button when that is shown.
  final IconData? suffixIcon;

  /// Shown in onSurfaceVariant when [value] is `null` (e.g. "날짜 선택").
  final String? placeholder;

  /// Screen reader label when it differs from [label] (e.g. "면접 날짜" for
  /// the field labelled "날짜").
  final String? semanticsLabel;

  /// Screen reader form of [value] (e.g. "2026년 12월 21일 월요일").
  final String? semanticsValue;

  /// Adds the semantics hint "필수".
  final bool isRequired;
  final bool enabled;
  final String? errorText;
  final String? helperText;

  /// Clears the value; when set and a value exists, a 48 dp clear button
  /// with [clearTooltip] replaces [suffixIcon].
  final VoidCallback? onClear;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = this.value;
    final onClear = this.onClear;
    final prefixIcon = this.prefixIcon;
    final suffixIcon = this.suffixIcon;
    final Widget? suffix = value != null && onClear != null
        ? IconButton(
            onPressed: enabled ? onClear : null,
            icon: const Icon(Icons.close),
            tooltip: clearTooltip ?? l10n.clearField(label),
          )
        : suffixIcon == null
        ? null
        : ExcludeSemantics(
            child: Icon(suffixIcon, color: scheme.onSurfaceVariant),
          );
    final shown = value ?? placeholder;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: semanticsLabel ?? label,
      value: semanticsValue ?? value ?? l10n.notSelected,
      hint: isRequired ? l10n.requiredHint : null,
      onTapHint: l10n.changeTapHint,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.extraSmall),
        child: InputDecorator(
          isEmpty: shown == null,
          decoration: InputDecoration(
            label: ExcludeSemantics(child: Text(label)),
            helperText: helperText,
            helperMaxLines: 3,
            errorText: errorText,
            errorMaxLines: 3,
            enabled: enabled,
            prefixIcon: prefixIcon == null
                ? null
                : ExcludeSemantics(child: Icon(prefixIcon)),
            suffixIcon: suffix,
          ),
          child: ExcludeSemantics(
            child: Text(
              shown ?? '',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: value == null ? scheme.onSurfaceVariant : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
