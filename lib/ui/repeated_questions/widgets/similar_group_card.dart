import 'package:material_ui/material_ui.dart';

import '../../../domain/models/similar_group.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/tappable_card.dart';

/// "{type} › {name}" of the most frequent category, plus " 외 {m}개" when
/// the group spans more; `null` when the server sent no category.
String? groupCategorySummary(AppLocalizations l10n, SimilarGroup group) {
  final main = group.mainCategory;
  if (main == null) return null;
  final path = categoryPath(l10n, main.questionType, main.categoryName);
  final others = group.otherCategoryCount;
  return others > 0 ? l10n.groupCategoryMore(path, others) : path;
}

/// One similar-question group on 11's "비슷한 질문" view: 11's card anatomy
/// with the category summary as the caption and the representative
/// question as the title (handoff 16 B). No similarity score.
class SimilarGroupCard extends StatelessWidget {
  const SimilarGroupCard({
    super.key,
    required this.group,
    required this.today,
    required this.onTap,
  });

  final SimilarGroup group;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final category = groupCategorySummary(l10n, group);
    final average = group.averageRating;
    final semantics = [
      l10n.similarGroupSemanticsPrefix,
      ?category,
      group.representativeContent,
      l10n.similarGroupSemanticsStats(group.companyCount, group.questionCount),
      if (average != null)
        l10n.similarGroupSemanticsRating(
          average.display,
          ratingLabel(l10n, average.rounded),
        ),
      l10n.similarGroupSemanticsRecent(
        formatRecentDateForSemantics(group.lastAskedAt, today),
      ),
    ].join('. ');
    return TappableCard(
      semanticsLabel: '$semantics.',
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (category != null) ...[
            Text(category, style: secondary),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            group.representativeContent,
            style: theme.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RepeatBadge(companyCount: group.companyCount),
              Text(
                l10n.questionCountRecent(
                  group.questionCount,
                  formatRecentDate(group.lastAskedAt, today),
                ),
                style: secondary,
              ),
            ],
          ),
          if (average != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.averageRatingLabel, style: secondary),
                RatingBadge.average(average: average),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
