import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../theme/dimens.dart';
import 'form_view_model.dart';

// Building blocks for the full-screen create/edit forms (06, 08, 10). 06 and
// 08 have no mockup; they follow decisions.md #19 (full-screen dialog with
// 저장 in the app bar) and the sheet patterns of 05. 10 has a mockup and
// customizes the spacing, header and discard copy.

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

/// Form-level error: icon + messages on the error container (7.24 : 1).
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner({super.key, required this.messages});

  final List<String> messages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onErrorContainer,
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.error_outline,
                size: AppIconSize.inButton,
                color: scheme.onErrorContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final message in messages) Text(message, style: style),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A field that opens a picker (sheet, date or time) instead of the
/// keyboard. Looks like an outlined text field; announced as a button
/// "{label} {value}". Optional fields get a clear button when filled.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.enabled = true,
    this.errorText,
    this.helperText,
    this.onClear,
  });

  final String label;

  /// Display text, or `null` when nothing is chosen.
  final String? value;

  /// Trailing icon when there is nothing to clear.
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final String? errorText;
  final String? helperText;

  /// Clears the value; when set and a value exists, a clear button replaces
  /// the trailing icon.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final value = this.value;
    final onClear = this.onClear;
    final Widget suffix = value != null && onClear != null
        ? IconButton(
            onPressed: enabled ? onClear : null,
            icon: const Icon(Icons.close),
            tooltip: l10n.clearField(label),
          )
        : ExcludeSemantics(child: Icon(icon));
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      onTapHint: l10n.selectTapHint,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.extraSmall),
        child: InputDecorator(
          isEmpty: value == null,
          decoration: InputDecoration(
            labelText: label,
            helperText: helperText,
            helperMaxLines: 3,
            errorText: errorText,
            errorMaxLines: 3,
            enabled: enabled,
            suffixIcon: suffix,
          ),
          child: Text(value ?? '', style: theme.textTheme.bodyLarge),
        ),
      ),
    );
  }
}

/// A label above a non-text control (e.g. a SegmentedButton) with an error
/// line below, matching text field error styling.
class LabeledFormControl extends StatelessWidget {
  const LabeledFormControl({
    super.key,
    required this.label,
    required this.child,
    this.errorText,
  });

  final String label;
  final Widget child;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: errorText == null
                    ? scheme.onSurfaceVariant
                    : scheme.error,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          child,
          if (errorText case final errorText?)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.lg,
                top: AppSpacing.xs,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  errorText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
