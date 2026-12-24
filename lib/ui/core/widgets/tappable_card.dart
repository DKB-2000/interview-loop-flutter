import 'package:material_ui/material_ui.dart';

import '../theme/dimens.dart';

/// A whole-card tap target (`Card.filled` on surfaceContainerLow, radius
/// medium) announced as one button with [semanticsLabel]. Optional
/// [trailing] (e.g. a chevron) is decorative. [verticalPadding] is `lg` by
/// default; compact cards (09's similar candidates) use `md`.
class TappableCard extends StatelessWidget {
  const TappableCard({
    super.key,
    required this.semanticsLabel,
    required this.onTap,
    required this.child,
    this.trailing,
    this.verticalPadding = AppSpacing.lg,
  });

  final String semanticsLabel;
  final VoidCallback onTap;
  final Widget child;
  final Widget? trailing;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: semanticsLabel,
      onTap: onTap,
      child: Card.filled(
        margin: EdgeInsets.zero,
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              top: verticalPadding,
              bottom: verticalPadding,
              end: trailing == null ? AppSpacing.lg : AppSpacing.sm,
            ),
            child: trailing == null
                ? child
                : Row(
                    children: [
                      Expanded(child: child),
                      const SizedBox(width: AppSpacing.sm),
                      trailing,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
