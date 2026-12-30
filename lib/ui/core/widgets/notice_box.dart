import 'package:material_ui/material_ui.dart';

import '../theme/dimens.dart';

/// Notice of 02 and 15: `surfaceContainerHighest`, radius small, 20 dp icon,
/// an optional title and a `bodyMedium` text (tokens.md §10).
class NoticeBox extends StatelessWidget {
  const NoticeBox({
    super.key,
    required this.body,
    this.title,
    this.icon = Icons.info_outline,
    this.iconColor,
  });

  final String? title;
  final String body;
  final IconData icon;

  /// `onSurfaceVariant` when `null`.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(
              icon,
              size: AppIconSize.notice,
              color: iconColor ?? scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title case final title?) ...[
                  Text(title, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.xxs),
                ],
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
