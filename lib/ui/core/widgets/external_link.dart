import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../theme/dimens.dart';

/// Opens [uri] outside the app; `false` when it could not be opened.
typedef ExternalUrlOpener = Future<bool> Function(Uri uri);

/// Opens [uri] in the external browser.
Future<bool> launchExternalUrl(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Opens [uri] with [opener]; shows "링크를 열지 못했어요" when that fails.
Future<void> openExternalLink(
  BuildContext context,
  Uri uri, {
  ExternalUrlOpener opener = launchExternalUrl,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppLocalizations.of(context).linkOpenFailedShort;
  bool opened;
  try {
    opened = await opener(uri);
  } on Exception {
    opened = false;
  }
  if (!opened && messenger.mounted) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failed)));
  }
}

/// `TextButton.icon` with `open_in_new` (decorative) that opens a page in
/// the external browser; min height 48.
class ExternalLinkButton extends StatelessWidget {
  const ExternalLinkButton({
    super.key,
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
