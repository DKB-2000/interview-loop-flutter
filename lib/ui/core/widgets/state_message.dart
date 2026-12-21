import 'package:material_ui/material_ui.dart';

import '../theme/dimens.dart';

/// Visual tone of a [StateMessage] illustration circle.
enum StateMessageTone { neutral, error }

/// Empty / error block: icon in an 80 dp circle, title, body, optional
/// action (handoff 04 frames 4, 5, 7 and 05 frame 10).
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.tone = StateMessageTone.neutral,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final StateMessageTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (circle, iconColor) = switch (tone) {
      StateMessageTone.neutral => (
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
      StateMessageTone.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
    };
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSizes.illustrationCircle,
            height: AppSizes.illustrationCircle,
            decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
            child: Icon(icon, size: AppIconSize.illustration, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (action case final action?) ...[
            const SizedBox(height: AppSpacing.xl),
            action,
          ],
        ],
      ),
    );
  }
}

/// Centers a [StateMessage] in the remaining space and keeps it scrollable
/// (for pull-to-refresh and large text).
class ScrollableStateMessage extends StatelessWidget {
  const ScrollableStateMessage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}
