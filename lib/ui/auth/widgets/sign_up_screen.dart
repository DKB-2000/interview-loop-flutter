import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/forms/form_widgets.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/external_link.dart';
import '../../core/widgets/progress_button.dart';
import '../view_models/auth_form_view_model.dart';
import '../view_models/sign_up_view_model.dart';
import 'auth_form_widgets.dart';

/// Screen 03 회원가입 (handoff 01), pushed over 02. Pops with an email when
/// the user chooses "이 이메일로 로그인".
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    required this.viewModel,
    required this.privacyPolicyUrl,
    this.openUrl = launchExternalUrl,
  });

  final SignUpViewModel viewModel;

  /// The privacy text and link are hidden while this is `null`.
  final Uri? privacyPolicyUrl;
  final ExternalUrlOpener openUrl;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmationFocus = FocusNode();

  SignUpViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmationFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!mounted || _viewModel.submitting) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final request = _viewModel.submit.execute();
    if (_viewModel.failsValidation) {
      _showFieldIssue();
    } else {
      FocusScope.of(context).unfocus();
      announce(context, l10n.signingUpAnnouncement);
    }
    await request;
    // After a success the app replaces this screen.
    if (!mounted || _viewModel.submit.completed) return;
    if (_viewModel.failsValidation) return;
    if (_viewModel.failure case final failure?) {
      showAuthFailure(
        context,
        failure,
        offlineText: l10n.signUpFailedOffline,
        serverText: l10n.signUpFailed,
        onRetry: _submit,
      );
    } else {
      _showFieldIssue(); // 400 with field errors or 409.
    }
  }

  void _showFieldIssue() {
    final field = _viewModel.firstFieldWithIssue;
    if (field == null) return;
    final l10n = AppLocalizations.of(context);
    switch (field) {
      case AuthField.email:
        _emailFocus.requestFocus();
      case AuthField.password:
        _passwordFocus.requestFocus();
      case AuthField.passwordConfirmation:
        _confirmationFocus.requestFocus();
    }
    final text = field == AuthField.email && _viewModel.emailTaken
        ? l10n.emailTaken
        : authIssueText(l10n, field, _viewModel.issueFor(field));
    if (text != null) announce(context, text);
  }

  void _backToLogin([String? email]) => Navigator.of(context).pop(email);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final privacyPolicyUrl = widget.privacyPolicyUrl;
    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _viewModel.submit]),
      builder: (context, _) {
        final submitting = _viewModel.submitting;
        final emailTaken = _viewModel.emailTaken;
        return PopScope<String>(
          // The account may already have been created.
          canPop: !submitting,
          onPopInvokedWithResult: (didPop, _) {
            // Its "다시 시도" belongs to this screen.
            if (didPop) ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: submitting ? null : _backToLogin,
                icon: const Icon(Icons.arrow_back),
                tooltip: l10n.back,
              ),
              title: Text(l10n.signUp),
            ),
            body: AuthFormBody(
              children: [
                const SizedBox(height: AppSpacing.lg),
                EmailField(
                  controller: _email,
                  focusNode: _emailFocus,
                  nextFocus: _passwordFocus,
                  viewModel: _viewModel,
                  helperText: l10n.signUpEmailHelper,
                  errorText: emailTaken ? l10n.emailTaken : null,
                ),
                if (emailTaken)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () => _backToLogin(_viewModel.email.trim()),
                      child: Text(l10n.loginWithThisEmail),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                PasswordField(
                  field: AuthField.password,
                  controller: _password,
                  focusNode: _passwordFocus,
                  nextFocus: _confirmationFocus,
                  viewModel: _viewModel,
                  onChanged: _viewModel.setPassword,
                  autofillHint: AutofillHints.newPassword,
                  helperText: l10n.passwordLengthHelper,
                  toggleLabel: _viewModel.passwordVisible
                      ? l10n.hideBothPasswords
                      : l10n.showBothPasswords,
                ),
                const SizedBox(height: AppSpacing.xl),
                PasswordField(
                  field: AuthField.passwordConfirmation,
                  controller: _confirmation,
                  focusNode: _confirmationFocus,
                  viewModel: _viewModel,
                  onChanged: _viewModel.setConfirmation,
                  autofillHint: AutofillHints.newPassword,
                  onSubmit: _submit,
                ),
                const SizedBox(height: AppSpacing.sm),
                FormInfoLine(
                  icon: Icons.info_outline,
                  text: l10n.noPasswordResetNote,
                ),
                if (privacyPolicyUrl != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    l10n.signUpPrivacyText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ExternalLinkButton(
                      label: l10n.viewPrivacyPolicy,
                      onPressed: () => openExternalLink(
                        context,
                        privacyPolicyUrl,
                        opener: widget.openUrl,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ] else
                  const SizedBox(height: AppSpacing.xl),
                ProgressButton(
                  label: l10n.signUpAction,
                  busyLabel: l10n.signingUp,
                  busy: submitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.sm),
                AuthSwitchRow(
                  question: l10n.haveAccount,
                  action: l10n.login,
                  onPressed: submitting ? null : _backToLogin,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
