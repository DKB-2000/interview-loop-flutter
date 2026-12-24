import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/dimens.dart';
import '../view_models/settings_view_model.dart';

/// Opens the licenses page; [appVersion] is "{version} ({build})" or
/// `null` while unknown.
typedef OpenLicenses = Future<void> Function(String? appVersion);

/// Text scale above which the version moves from trailing to the subtitle
/// (handoff 14 "Text scaling").
const _versionToSubtitleScale = 1.5;

/// Screen 14 설정 (tab 4), pre-auth build (handoff 14 frame 2): only the
/// 정보 section. The 계정 section (account, 로그아웃, 회원 탈퇴) is omitted
/// until auth exists, and 개인정보처리방침 until its URL is decided
/// (API gap 5).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.viewModel,
    required this.onOpenLicenses,
  });

  final SettingsViewModel viewModel;
  final OpenLicenses onOpenLicenses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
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
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.settingsInfoSection,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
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
