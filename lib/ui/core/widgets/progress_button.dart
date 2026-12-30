import 'package:material_ui/material_ui.dart';

import '../theme/dimens.dart';

/// Full-width `FilledButton` whose label becomes an 18 dp progress indicator
/// and [busyLabel] while [busy] (02, 03, 15). Taps are ignored meanwhile, but
/// the button keeps its normal colors.
class ProgressButton extends StatelessWidget {
  const ProgressButton({
    super.key,
    required this.label,
    required this.busyLabel,
    required this.busy,
    required this.onPressed,
    this.destructive = false,
  });

  final String label;
  final String busyLabel;
  final bool busy;

  /// `null` disables the button.
  final VoidCallback? onPressed;

  /// Uses `error` / `onError`.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: destructive
            ? FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              )
            : null,
        onPressed: busy ? () {} : onPressed,
        child: busy
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: AppIconSize.inButton,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: destructive ? scheme.onError : scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(child: Text(busyLabel)),
                ],
              )
            : Text(label),
      ),
    );
  }
}
