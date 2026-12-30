import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/skeleton.dart';
import '../view_models/settings_view_model.dart';
import 'settings_screen.dart';

/// The 계정 section of 14: the account, 로그아웃 and 회원 탈퇴. The last two
/// work even while the account cannot be loaded.
class AccountSection extends StatelessWidget {
  const AccountSection({
    super.key,
    required this.viewModel,
    required this.onDeleteAccount,
  });

  final SettingsViewModel viewModel;
  final VoidCallback onDeleteAccount;

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.logoutDialogTitle),
        content: Text(l10n.logoutDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    // The app shows 02 when the session state changes.
    if (confirmed ?? false) await viewModel.logout();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionHeader(l10n.settingsAccountSection),
        _AccountTile(viewModel: viewModel),
        ListTile(
          leading: const Icon(Icons.logout),
          title: Text(l10n.logout),
          onTap: () => _confirmLogout(context),
        ),
        ListTile(
          leading: const Icon(Icons.person_remove_outlined),
          title: Text(l10n.deleteAccount),
          trailing: const Icon(Icons.chevron_right),
          onTap: onDeleteAccount,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Divider(),
        ),
      ],
    );
  }
}

/// The email, two skeleton bars while it loads, or an inline error.
class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final icon = Icon(
      Icons.account_circle_outlined,
      color: scheme.onSurfaceVariant,
    );

    if (viewModel.email case final email?) {
      return Semantics(
        container: true,
        label: l10n.accountSemantics(email),
        excludeSemantics: true,
        child: ListTile(
          minTileHeight: AppSizes.accountRowMinHeight,
          leading: icon,
          title: Text(email, style: theme.textTheme.bodyLarge),
          subtitle: Text(l10n.signedInAccount, style: secondary),
        ),
      );
    }
    if (viewModel.accountFailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            minTileHeight: AppSizes.accountRowMinHeight,
            leading: Icon(Icons.error_outline, color: scheme.error),
            title: Text(l10n.accountLoadFailed),
            subtitle: Text(l10n.accountLoadFailedBody, style: secondary),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.lg),
            child: TextButton.icon(
              onPressed: viewModel.loadAccount.execute,
              icon: const Icon(Icons.refresh, size: AppIconSize.inButton),
              label: Text(l10n.retry),
            ),
          ),
        ],
      );
    }
    return Semantics(
      container: true,
      label: l10n.loadingAccount,
      child: ListTile(
        minTileHeight: AppSizes.accountRowMinHeight,
        leading: icon,
        title: const Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: AppSizes.accountSkeletonWidth,
            child: SkeletonBar(widthFactor: 1, height: AppSpacing.lg),
          ),
        ),
        subtitle: const Padding(
          padding: EdgeInsets.only(top: AppSpacing.sm),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: AppSizes.accountSubtitleSkeletonWidth,
              child: SkeletonBar(widthFactor: 1, height: AppSpacing.md),
            ),
          ),
        ),
      ),
    );
  }
}
