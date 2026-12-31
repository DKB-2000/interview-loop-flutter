import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../theme/dimens.dart';

/// A chip with a trailing drop-down arrow that opens a sheet.
class DropdownChip extends StatelessWidget {
  const DropdownChip({
    super.key,
    required this.label,
    required this.semanticsLabel,
    required this.selected,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final String semanticsLabel;
  final bool selected;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: semanticsLabel,
      onTapHint: l10n.changeTapHint,
      onTap: onPressed,
      excludeSemantics: true,
      child: FilterChip(
        avatar: icon == null ? null : Icon(icon, size: AppIconSize.inButton),
        showCheckmark: false,
        selected: selected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label)),
            const Icon(Icons.arrow_drop_down, size: AppIconSize.inButton),
          ],
        ),
        onSelected: (_) => onPressed(),
      ),
    );
  }
}
