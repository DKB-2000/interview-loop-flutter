import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/forms/form_widgets.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/notice_box.dart';
import '../../core/widgets/progress_button.dart';
import '../view_models/delete_account_view_model.dart';

/// Screen 15 회원 탈퇴 (`/settings/delete-account`, handoff 14 frames 6–8).
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key, required this.viewModel});

  final DeleteAccountViewModel viewModel;

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  DeleteAccountViewModel get _viewModel => widget.viewModel;

  Future<void> _delete() async {
    if (!mounted || !_viewModel.canDelete) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    SemanticsService.sendAnnouncement(
      View.of(context),
      l10n.deletingAccountAnnouncement,
      Directionality.of(context),
    ).ignore();
    await _viewModel.delete.execute();
    if (!mounted || _viewModel.delete.completed) return;
    showFormSnackBar(
      context,
      l10n.deleteAccountFailed,
      action: SnackBarAction(label: l10n.retry, onPressed: _delete),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final email = _viewModel.email;
    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _viewModel.delete]),
      builder: (context, _) {
        final deleting = _viewModel.deleting;
        return PopScope<void>(
          canPop: !deleting,
          onPopInvokedWithResult: (didPop, _) {
            // Its "다시 시도" belongs to this screen.
            if (didPop) ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: deleting ? null : () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                tooltip: l10n.back,
              ),
              title: Text(l10n.deleteAccount),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.deleteAccountHeadline,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  email == null
                      ? l10n.deleteAccountBody
                      : l10n.deleteAccountBodyWithEmail(email),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final item in [
                  l10n.deletedApplications,
                  l10n.deletedQuestions,
                  l10n.deletedCategories,
                  l10n.deletedLogin,
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.delete_outline,
                            size: AppIconSize.notice,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(item, style: theme.textTheme.bodyLarge),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                NoticeBox(body: l10n.deleteAccountIrreversible),
                const SizedBox(height: AppSpacing.sm),
                CheckboxListTile(
                  value: _viewModel.agreed,
                  onChanged: deleting
                      ? null
                      : (value) => _viewModel.setAgreed(agreed: value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l10n.deleteAccountAgree,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: ProgressButton(
                  label: l10n.deleteAccount,
                  busyLabel: l10n.deletingAccount,
                  busy: deleting,
                  onPressed: _viewModel.canDelete ? _delete : null,
                  destructive: true,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
