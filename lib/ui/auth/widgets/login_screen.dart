import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/notice_box.dart';
import '../../core/widgets/progress_button.dart';
import '../view_models/auth_form_view_model.dart';
import '../view_models/login_view_model.dart';
import 'auth_form_widgets.dart';

/// Screen 02 로그인 (handoff 01): the root while signed out.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.viewModel,
    required this.onOpenSignUp,
  });

  final LoginViewModel viewModel;

  /// Pushes 03. Completes with an email when the user chose "이 이메일로
  /// 로그인" there.
  final Future<String?> Function() onOpenSignUp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final _email = TextEditingController(text: _viewModel.email);
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _noticeKey = GlobalKey();

  LoginViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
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
      announce(context, l10n.loggingInAnnouncement);
    }
    await request;
    // After a success the app replaces this screen.
    if (!mounted || _viewModel.submit.completed) return;
    if (_viewModel.failsValidation) return;
    if (_viewModel.failure case final failure?) {
      showAuthFailure(
        context,
        failure,
        offlineText: l10n.loginFailedOffline,
        serverText: l10n.loginFailed,
        onRetry: _submit,
      );
    } else if (_viewModel.notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_noticeKey.currentContext case final notice?) {
          Scrollable.ensureVisible(notice).ignore();
        }
      });
    } else {
      _showFieldIssue(); // 400 with field errors.
    }
  }

  void _showFieldIssue() {
    final field = _viewModel.firstFieldWithIssue;
    if (field == null) return;
    (field == AuthField.email ? _emailFocus : _passwordFocus).requestFocus();
    final text = authIssueText(
      AppLocalizations.of(context),
      field,
      _viewModel.issueFor(field),
    );
    if (text != null) announce(context, text);
  }

  Future<void> _openSignUp() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final email = await widget.onOpenSignUp();
    if (!mounted || email == null) return;
    _viewModel.useEmail(email);
    _email.text = email;
    _password.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([_viewModel, _viewModel.submit]),
        builder: (context, _) {
          final notice = _viewModel.notice;
          return AuthFormBody(
            children: [
              const SizedBox(height: AppSpacing.xxl),
              Text(
                l10n.wordmark,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                header: true,
                child: Text(l10n.login, style: theme.textTheme.headlineSmall),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.loginIntro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (notice != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Semantics(
                  key: _noticeKey,
                  container: true,
                  liveRegion: true,
                  child: _LoginNoticeBox(notice: notice),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              EmailField(
                controller: _email,
                focusNode: _emailFocus,
                nextFocus: _passwordFocus,
                viewModel: _viewModel,
              ),
              const SizedBox(height: AppSpacing.xl),
              PasswordField(
                field: AuthField.password,
                controller: _password,
                focusNode: _passwordFocus,
                viewModel: _viewModel,
                onChanged: _viewModel.setPassword,
                autofillHint: AutofillHints.password,
                onSubmit: _submit,
                toggleLabel: _viewModel.passwordVisible
                    ? l10n.hidePassword
                    : l10n.showPassword,
              ),
              const SizedBox(height: AppSpacing.xl),
              ProgressButton(
                label: l10n.login,
                busyLabel: l10n.loggingIn,
                busy: _viewModel.submitting,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.sm),
              AuthSwitchRow(
                question: l10n.newHere,
                action: l10n.signUp,
                onPressed: _viewModel.submitting ? null : _openSignUp,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LoginNoticeBox extends StatelessWidget {
  const _LoginNoticeBox({required this.notice});

  final LoginNotice notice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, body) = switch (notice) {
      LoginNotice.sessionExpired => (
        l10n.sessionExpiredTitle,
        l10n.sessionExpiredBody,
      ),
      LoginNotice.storageError => (
        l10n.storageErrorTitle,
        l10n.storageErrorBody,
      ),
      LoginNotice.deleteNeedsLogin => (
        l10n.sessionExpiredTitle,
        l10n.deleteNeedsLoginBody,
      ),
      LoginNotice.deleteUnconfirmed => (
        l10n.sessionExpiredTitle,
        l10n.deleteUnconfirmedBody,
      ),
      LoginNotice.wrongCredentials => (
        l10n.wrongCredentialsTitle,
        l10n.wrongCredentialsBody,
      ),
    };
    final isError = notice == LoginNotice.wrongCredentials;
    return NoticeBox(
      title: title,
      body: body,
      icon: isError ? Icons.error_outline : Icons.info_outline,
      iconColor: isError ? Theme.of(context).colorScheme.error : null,
    );
  }
}
