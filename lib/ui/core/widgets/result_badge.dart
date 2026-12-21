import 'package:material_ui/material_ui.dart';

import '../../../domain/models/application.dart';
import '../../../l10n/app_localizations.dart';
import '../localization/enum_labels.dart';
import '../theme/app_status_colors.dart';
import '../theme/dimens.dart';

/// Result badge: icon + text on the status color pair (tokens.md extended
/// colors). The icon is decorative; the text carries the meaning.
class ResultBadge extends StatelessWidget {
  const ResultBadge({super.key, required this.result});

  final ApplicationResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppStatusColors.of(context);
    final (pair, icon) = switch (result) {
      ApplicationResult.inProgress => (colors.resultInProgress, Icons.schedule),
      ApplicationResult.passed => (
        colors.resultPassed,
        Icons.check_circle_outline,
      ),
      ApplicationResult.rejected => (
        colors.resultRejected,
        Icons.cancel_outlined,
      ),
      ApplicationResult.withdrawn => (
        colors.resultWithdrawn,
        Icons.remove_circle_outline,
      ),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.badgeHeight),
      padding: const EdgeInsetsDirectional.only(
        start: 6,
        end: AppSpacing.sm,
        top: AppSpacing.xxs,
        bottom: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: pair.container,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(
              icon,
              size: AppIconSize.inBadge,
              color: pair.onContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              result.label(l10n),
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: pair.onContainer),
            ),
          ),
        ],
      ),
    );
  }
}
