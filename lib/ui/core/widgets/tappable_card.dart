import 'package:material_ui/material_ui.dart';

import '../theme/dimens.dart';

/// A whole-card tap target (`Card.filled` on surfaceContainerLow, radius
/// medium) announced as one button with [semanticsLabel]. Optional
/// [trailing] (e.g. a chevron) is decorative. [verticalPadding] is `lg` by
/// default; compact cards (09's similar candidates) use `md`.
///
/// A [footer] (13's 준비 완료 button) sits in the card below the tap target,
/// with its own semantics and padding.
class TappableCard extends StatelessWidget {
  const TappableCard({
    super.key,
    required this.semanticsLabel,
    required this.onTap,
    required this.child,
    this.trailing,
    this.verticalPadding = AppSpacing.lg,
    this.footer,
  });

  final String semanticsLabel;
  final VoidCallback onTap;
  final Widget child;
  final Widget? trailing;
  final double verticalPadding;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    final footer = this.footer;
    final body = InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.lg,
          top: verticalPadding,
          bottom: footer == null ? verticalPadding : AppSpacing.sm,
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
    );
    if (footer == null) return _button(_card(context, body));
    return _card(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_button(body), footer],
      ),
    );
  }

  Widget _button(Widget child) => Semantics(
    container: true,
    button: true,
    excludeSemantics: true,
    label: semanticsLabel,
    onTap: onTap,
    child: child,
  );

  Widget _card(BuildContext context, Widget child) {
    return Card.filled(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: child,
    );
  }
}
