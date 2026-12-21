import 'package:material_ui/material_ui.dart';

import '../../../domain/models/application.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/result_badge.dart';
import '../../core/widgets/skeleton.dart';

/// Text scale from which the badge moves under the company name and the
/// position may use two lines (handoff 04).
const _largeTextScale = 1.3;

/// One application in the list (handoff 04, layout item 5).
class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.today,
    required this.onTap,
  });

  final Application application;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >= _largeTextScale;

    final source = application.source.label(l10n);
    final days = application.deadlineDaysLeft(today);
    final deadlineText = switch (days) {
      null => null,
      0 => l10n.deadlineToday,
      final d => l10n.deadlineDays(d),
    };
    final appliedAt = application.appliedAt;
    final metaRest = deadlineText != null
        ? source
        : appliedAt == null
        ? source
        : '$source · ${l10n.appliedOn(formatDate(appliedAt))}';
    final metaPlain = deadlineText == null
        ? metaRest
        : '$deadlineText · $metaRest';
    final stage = stageLine(l10n, application.stageType, application.stageName);
    final resultLabel = application.result.label(l10n);

    final company = Text(
      application.companyName,
      style: theme.textTheme.titleMedium,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final badge = ResultBadge(result: application.result);
    final metaStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: l10n.applicationCardSemantics(
        application.companyName,
        application.position,
        resultLabel,
        stage,
        metaPlain,
      ),
      onTap: onTap,
      child: Card.filled(
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isLargeText) ...[
                  company,
                  const SizedBox(height: AppSpacing.xs),
                  badge,
                ] else
                  Row(
                    children: [
                      Expanded(child: company),
                      const SizedBox(width: AppSpacing.sm),
                      badge,
                    ],
                  ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  application.position,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: isLargeText ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(stage, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                Text.rich(
                  TextSpan(
                    children: [
                      if (deadlineText != null) ...[
                        TextSpan(
                          text: deadlineText,
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: ' · '),
                      ],
                      TextSpan(text: metaRest),
                    ],
                  ),
                  style: metaStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading placeholder shaped like [ApplicationCard].
class ApplicationCardSkeleton extends StatelessWidget {
  const ApplicationCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBar(widthFactor: 0.45, height: 18),
            SizedBox(height: AppSpacing.sm),
            SkeletonBar(widthFactor: 0.7),
            SizedBox(height: AppSpacing.sm),
            SkeletonBar(widthFactor: 0.35),
            SizedBox(height: AppSpacing.sm),
            SkeletonBar(widthFactor: 0.5, height: 12),
          ],
        ),
      ),
    );
  }
}
