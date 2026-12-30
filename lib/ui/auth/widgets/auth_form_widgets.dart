import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/forms/form_view_model.dart';
import '../../core/forms/form_widgets.dart';
import '../../core/theme/dimens.dart';
import '../view_models/auth_form_view_model.dart';

// Shared by 02 로그인 and 03 회원가입 (handoff 01 "Shared rules" and "Field
// settings").

/// Announces [message] to screen readers.
void announce(BuildContext context, String message) {
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  ).ignore();
}

/// The scrolling page: nothing is pinned to the bottom.
class AuthFormBody extends StatelessWidget {
  const AuthFormBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            // The default action would offer to save a password that failed
            // or was abandoned. The app commits it after a success.
            child: AutofillGroup(
              onDisposeAction: AutofillContextAction.cancel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 이메일. "다음" goes to [nextFocus].
class EmailField extends StatelessWidget {
  const EmailField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.nextFocus,
    required this.viewModel,
    this.helperText,
    this.errorText,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode nextFocus;
  final AuthFormViewModel viewModel;
  final String? helperText;

  /// Replaces the view model's issue.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: viewModel.setEmail,
      onEditingComplete: nextFocus.requestFocus,
      readOnly: viewModel.submitting,
      autofillHints: const [AutofillHints.username, AutofillHints.email],
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: l10n.emailLabel,
        helperText: helperText,
        helperMaxLines: 3,
        errorText:
            errorText ??
            authIssueText(
              l10n,
              AuthField.email,
              viewModel.issueFor(AuthField.email),
            ),
        errorMaxLines: 3,
      ),
    );
  }
}

/// 비밀번호 or 비밀번호 확인.
class PasswordField extends StatelessWidget {
  const PasswordField({
    super.key,
    required this.field,
    required this.controller,
    required this.focusNode,
    required this.viewModel,
    required this.onChanged,
    required this.autofillHint,
    this.nextFocus,
    this.onSubmit,
    this.helperText,
    this.toggleLabel,
  });

  final AuthField field;
  final TextEditingController controller;
  final FocusNode focusNode;
  final AuthFormViewModel viewModel;
  final ValueChanged<String> onChanged;
  final String autofillHint;

  /// Where "다음" goes (past the visibility toggle). `null` makes it "완료",
  /// which calls [onSubmit].
  final FocusNode? nextFocus;
  final VoidCallback? onSubmit;
  final String? helperText;

  /// Label of the show/hide button for the current state; `null` = no button.
  final String? toggleLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = viewModel.passwordVisible;
    final nextFocus = this.nextFocus;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onEditingComplete: nextFocus?.requestFocus,
      onSubmitted: nextFocus == null ? (_) => onSubmit?.call() : null,
      readOnly: viewModel.submitting,
      autofillHints: [autofillHint],
      keyboardType: TextInputType.visiblePassword,
      textInputAction: nextFocus == null
          ? TextInputAction.done
          : TextInputAction.next,
      obscureText: !visible,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: field == AuthField.password
            ? l10n.passwordLabel
            : l10n.passwordConfirmationLabel,
        helperText: helperText,
        helperMaxLines: 3,
        errorText: authIssueText(l10n, field, viewModel.issueFor(field)),
        errorMaxLines: 3,
        suffixIcon: toggleLabel == null
            ? null
            : IconButton(
                onPressed: viewModel.submitting
                    ? null
                    : viewModel.togglePasswordVisible,
                // The icon shows what a tap does.
                icon: Icon(
                  visible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                tooltip: toggleLabel,
              ),
      ),
    );
  }
}

/// "처음이신가요? 회원가입" / "이미 계정이 있나요? 로그인".
class AuthSwitchRow extends StatelessWidget {
  const AuthSwitchRow({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  final String question;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton(onPressed: onPressed, child: Text(action)),
      ],
    );
  }
}

/// Copy for [issue] under [field].
String? authIssueText(
  AppLocalizations l10n,
  AuthField field,
  FieldIssue? issue,
) => switch (field) {
  AuthField.email => fieldIssueText(
    l10n,
    issue,
    requiredText: l10n.emailRequired,
    invalidText: l10n.emailInvalid,
    tooLongText: l10n.emailTooLong(AuthFormViewModel.emailMax),
  ),
  AuthField.password => fieldIssueText(
    l10n,
    issue,
    requiredText: l10n.passwordRequired,
    invalidText: l10n.passwordLengthInvalid,
  ),
  AuthField.passwordConfirmation => fieldIssueText(
    l10n,
    issue,
    requiredText: l10n.passwordConfirmationRequired,
    invalidText: l10n.passwordMismatch,
  ),
};

/// Shows the SnackBar for a failed request, with "다시 시도" when the same
/// request could work later.
void showAuthFailure(
  BuildContext context,
  AuthSubmitFailure failure, {
  required String offlineText,
  required String serverText,
  required VoidCallback onRetry,
}) => showFormSnackBar(
  context,
  failure == AuthSubmitFailure.offline ? offlineText : serverText,
  action: failure == AuthSubmitFailure.rejected
      ? null
      : SnackBarAction(
          label: AppLocalizations.of(context).retry,
          onPressed: onRetry,
        ),
);
