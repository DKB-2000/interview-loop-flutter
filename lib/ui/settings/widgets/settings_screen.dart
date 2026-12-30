import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/external_link.dart';
import '../view_models/settings_view_model.dart';
import 'account_section.dart';

/// Opens the licenses page; [appVersion] is "{version} ({build})" or
/// `null` while unknown.
typedef OpenLicenses = Future<void> Function(String? appVersion);

/// Text scale above which the version moves from trailing to the subtitle
/// (handoff 14 "Text scaling").
const _versionToSubtitleScale = 1.5;

/// Screen 14 설정 (tab 4). The 계정 section shows only when the build requires
/// login, and 개인정보처리방침 only when its URL is set (handoff 14).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.viewModel,
    required this.onOpenLicenses,
    this.onDeleteAccount,
    this.privacyPolicyUrl,
    this.openUrl = launchExternalUrl,
  });

  final SettingsViewModel viewModel;
  final OpenLicenses onOpenLicenses;

  /// Opens 15 회원 탈퇴.
  final VoidCallback? onDeleteAccount;

  /// The row is hidden while this is `null`.
  final Uri? privacyPolicyUrl;
  final ExternalUrlOpener openUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final version = viewModel.version;
          final versionText = version == null
              ? null
              : l10n.appVersionValue(version.version, version.buildNumber);
          return ListView(
            children: [
              if (viewModel.hasAccount)
                AccountSection(
                  viewModel: viewModel,
                  onDeleteAccount: () => onDeleteAccount?.call(),
                ),
              SettingsSectionHeader(l10n.settingsInfoSection),
              if (privacyPolicyUrl case final url?)
                MergeSemantics(
                  child: Semantics(
                    hint: l10n.externalBrowserHint,
                    child: ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(l10n.privacyPolicy),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () =>
                          openExternalLink(context, url, opener: openUrl),
                    ),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l10n.openSourceLicenses),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpenLicenses(versionText),
              ),
              _VersionTile(
                versionText: versionText,
                semanticsLabel: version == null
                    ? null
                    : l10n.appVersionSemantics(
                        version.version,
                        version.buildNumber,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Header of a settings section.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// "앱 버전" with "{version} ({build})"; not tappable. Shows no value while
/// loading or when the platform could not tell.
class _VersionTile extends StatelessWidget {
  const _VersionTile({required this.versionText, required this.semanticsLabel});

  final String? versionText;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final versionText = this.versionText;
    final value = versionText == null
        ? null
        : Text(
            versionText,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          );
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) > _versionToSubtitleScale;
    return Semantics(
      container: true,
      label: semanticsLabel ?? l10n.appVersion,
      excludeSemantics: true,
      child: ListTile(
        leading: const Icon(Icons.info_outline),
        title: Text(l10n.appVersion),
        subtitle: stacked ? value : null,
        trailing: stacked ? null : value,
      ),
    );
  }
}
