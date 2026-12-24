import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/dimens.dart';
import '../server_model_notices.dart';

/// Opens [uri] outside the app; `false` when it could not be opened.
typedef ExternalUrlOpener = Future<bool> Function(Uri uri);

Future<bool> _launchExternal(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Open-source licenses page (`/settings/licenses`, handoff 14 frame 9):
/// attribution for the server-side models first (CC BY-SA 4.0), then
/// Flutter's list of what the app bundles. Static: no loading or error.
class LicensesScreen extends StatelessWidget {
  const LicensesScreen({
    super.key,
    required this.appVersion,
    this.openUrl = _launchExternal,
  });

  /// "{version} ({build})" for Flutter's license page; `null` if unknown.
  final String? appVersion;
  final ExternalUrlOpener openUrl;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).linkOpenFailedShort;
    bool opened;
    try {
      opened = await openUrl(uri);
    } on Exception {
      opened = false;
    }
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    final notices = serverModelNotices(l10n);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.openSourceLicenses)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.licensesServerModelsSection,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: secondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.licensesServerModelsBody,
                  style: theme.textTheme.bodySmall?.copyWith(color: secondary),
                ),
                for (final notice in notices) ...[
                  const SizedBox(height: AppSpacing.md),
                  ServerModelCard(
                    notice: notice,
                    onOpenSource: () => _open(context, notice.sourceUrl),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                _ExternalLinkButton(
                  label: l10n.ccBySaFullText,
                  onPressed: () => _open(context, ccBySa40Url),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm),
            child: Divider(height: 1),
          ),
          ListTile(
            title: Text(l10n.bundledOpenSource),
            subtitle: Text(l10n.bundledOpenSourceBody),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: licensePageApplicationName,
              applicationVersion: appVersion,
            ),
          ),
        ],
      ),
    );
  }
}

/// One server-side model: id, key/value rows and its model page link.
class ServerModelCard extends StatelessWidget {
  const ServerModelCard({
    super.key,
    required this.notice,
    required this.onOpenSource,
  });

  final ServerModelNotice notice;
  final VoidCallback onOpenSource;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = theme.textTheme.bodySmall;
    return Card.filled(
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notice.modelId, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            for (final row in notice.rows)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: AppSizes.licenseKeyColumn,
                        child: Text(
                          row.key,
                          style: body?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          row.value,
                          style: body?.copyWith(color: scheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            _ExternalLinkButton(
              label: l10n.viewModelPage,
              semanticsLabel: l10n.viewModelPageSemantics(notice.modelId),
              onPressed: onOpenSource,
            ),
          ],
        ),
      ),
    );
  }
}

/// `TextButton.icon` with `open_in_new` (decorative) that opens a page in
/// the external browser; min height 48.
class _ExternalLinkButton extends StatelessWidget {
  const _ExternalLinkButton({
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
  });

  final String label;
  final String? semanticsLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      link: true,
      label: semanticsLabel ?? label,
      hint: l10n.externalBrowserHint,
      excludeSemantics: true,
      onTap: onPressed,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppSizes.minTouchTarget),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.open_in_new, size: AppIconSize.inButton),
        label: Text(label),
      ),
    );
  }
}
