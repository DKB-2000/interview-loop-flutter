import 'package:material_ui/material_ui.dart';

import '../../../domain/models/interview.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/skeleton.dart';

/// "면접 기록 {count}" header plus the interview list or its inline
/// loading / empty / error card (handoff 05 items 5–6, frames 7–9).
///
/// A sliver so the list can be built lazily inside the detail scroll view.
class InterviewSection extends StatelessWidget {
  const InterviewSection({
    super.key,
    required this.interviews,
    required this.loaded,
    required this.loading,
    required this.failed,
    required this.onRetry,
    required this.onOpenInterview,
  });

  /// Newest first.
  final List<Interview> interviews;
  final bool loaded;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;
  final ValueChanged<Interview> onOpenInterview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Widget body;
    if (loaded && interviews.isNotEmpty) {
      body = SliverList.separated(
        itemCount: interviews.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final interview = interviews[index];
          return InterviewCard(
            key: ValueKey(interview.id),
            interview: interview,
            onTap: () => onOpenInterview(interview),
          );
        },
      );
    } else if (loaded) {
      body = const SliverToBoxAdapter(child: _EmptyCard());
    } else if (failed && !loading) {
      body = SliverToBoxAdapter(child: _ErrorCard(onRetry: onRetry));
    } else {
      body = SliverToBoxAdapter(
        child: Semantics(
          label: l10n.interviewsLoadingSemantics,
          child: const ExcludeSemantics(
            child: Column(
              children: [
                _InterviewCardSkeleton(),
                SizedBox(height: AppSpacing.sm),
                _InterviewCardSkeleton(),
              ],
            ),
          ),
        ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: _SectionHeader(count: loaded ? interviews.length : null),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          sliver: body,
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.count});

  final int? count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final count = this.count;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Text.rich(
          TextSpan(
            text: l10n.interviewSectionTitle,
            children: [
              if (count != null)
                TextSpan(
                  text: ' $count',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}

/// One interview row: "{n}차 면접 · {format}", date, review preview.
class InterviewCard extends StatelessWidget {
  const InterviewCard({
    super.key,
    required this.interview,
    required this.onTap,
  });

  final Interview interview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final review = interview.review;
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return MergeSemantics(
      child: Card.filled(
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.lg,
              top: AppSpacing.lg,
              bottom: AppSpacing.lg,
              right: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.interviewTitle(
                          interview.round,
                          interview.format.label(l10n),
                        ),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        formatDateTimeWithWeekday(
                          interview.interviewedAt,
                          locale,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (review != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          review,
                          style: secondary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card.filled(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            Icon(
              Icons.forum_outlined,
              size: AppIconSize.standard,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.interviewsEmptyTitle,
              style: theme.textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.interviewsEmptyBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card.filled(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            ExcludeSemantics(
              child: Icon(Icons.error_outline, color: scheme.error),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.interviewsErrorTitle,
              style: theme.textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _InterviewCardSkeleton extends StatelessWidget {
  const _InterviewCardSkeleton();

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
            SkeletonBar(widthFactor: 0.6, height: 12),
          ],
        ),
      ),
    );
  }
}
