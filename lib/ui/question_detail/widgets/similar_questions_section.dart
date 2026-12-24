import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/similar_question.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/tappable_card.dart';
import '../view_models/similar_questions_view_model.dart';

/// Text scale above which the rating badge moves under the head line (as
/// in 12).
const _stackHeadScale = 1.3;

/// "비슷한 질문 후보" on screen 09 (handoff 16, A): header, caption, up to 3
/// candidate cards with "더 보기" / "접기", or a status box (pending,
/// empty, error). Its failures never affect the rest of 09.
class SimilarQuestionsSection extends StatelessWidget {
  const SimilarQuestionsSection({
    super.key,
    required this.viewModel,
    required this.onOpen,
  });

  final SimilarQuestionsViewModel viewModel;
  final ValueChanged<SimilarQuestion> onOpen;

  void _toggle(BuildContext context) {
    final expanding = !viewModel.expanded;
    viewModel.toggleExpanded();
    if (!expanding) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      AppLocalizations.of(context)
          .similarExpandedAnnouncement(viewModel.items.length),
      Directionality.of(context),
    ).ignore();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final items = viewModel.items;
        final hasItems =
            viewModel.status == SimilarSectionStatus.ready && items.isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(count: hasItems ? items.length : null),
            if (hasItems) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.similarCaption,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            ..._buildContent(context, l10n),
          ],
        );
      },
    );
  }

  List<Widget> _buildContent(BuildContext context, AppLocalizations l10n) {
    switch (viewModel.status) {
      case SimilarSectionStatus.loading:
        return [const _LoadingCards()];
      case SimilarSectionStatus.pending:
        return [
          _StatusBox(
            icon: Icons.hourglass_empty,
            title: l10n.similarPendingTitle,
            body: l10n.similarPendingBody,
            actionLabel: l10n.similarRecheck,
            onAction: viewModel.checking ? null : viewModel.recheck,
          ),
        ];
      case SimilarSectionStatus.error:
        return [
          _StatusBox(
            icon: Icons.error_outline,
            error: true,
            title: l10n.similarErrorTitle,
            body: l10n.similarErrorBody,
            actionLabel: l10n.retry,
            onAction: viewModel.retry,
          ),
        ];
      case SimilarSectionStatus.ready when viewModel.items.isEmpty:
        return [
          _StatusBox(
            icon: Icons.info_outline,
            title: l10n.similarEmptyTitle,
            body: l10n.similarEmptyBody,
          ),
        ];
      case SimilarSectionStatus.ready:
        final visible = viewModel.visibleItems;
        final hidden = viewModel.hiddenCount;
        return [
          for (final (index, item) in visible.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.sm),
            SimilarQuestionCard(
              key: ValueKey(item.questionId),
              item: item,
              onTap: () => onOpen(item),
            ),
          ],
          if (hidden > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _toggle(context),
                icon: Icon(
                  viewModel.expanded ? Icons.expand_less : Icons.expand_more,
                ),
                iconAlignment: IconAlignment.end,
                label: Text(
                  viewModel.expanded
                      ? l10n.similarShowLess
                      : l10n.similarShowMore(hidden),
                ),
              ),
            ),
        ];
    }
  }
}

/// "비슷한 질문 후보" + "{n}개" (only when there are candidates), one
/// header node.
class _Header extends StatelessWidget {
  const _Header({required this.count});

  final int? count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final count = this.count;
    return MergeSemantics(
      child: Semantics(
        header: true,
        child: Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              l10n.similarSectionTitle,
              style: theme.textTheme.titleSmall?.copyWith(color: color),
            ),
            if (count != null)
              Text(
                l10n.similarCount(count),
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
          ],
        ),
      ),
    );
  }
}

/// One candidate: company · round · date with the rating badge, question
/// (2 lines), category. Whole card is one button. No score (decision 70).
class SimilarQuestionCard extends StatelessWidget {
  const SimilarQuestionCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final SimilarQuestion item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final stacked = MediaQuery.textScalerOf(context).scale(1) > _stackHeadScale;
    final typeLabel = item.questionType.label(l10n);

    final head = Text.rich(
      TextSpan(
        text: item.companyName,
        style: theme.textTheme.titleSmall,
        children: [
          TextSpan(
            text: l10n.similarHeadDetail(
              item.round,
              formatDateWithWeekday(item.interviewedAt, locale),
            ),
            style: secondary,
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final badge = RatingBadge(rating: item.rating);

    return TappableCard(
      verticalPadding: AppSpacing.md,
      semanticsLabel: l10n.similarCardSemantics(
        item.companyName,
        item.round,
        formatDateForSemantics(item.interviewedAt, locale),
        item.content,
        typeLabel,
        item.categoryName,
        item.rating,
        ratingLabel(l10n, item.rating),
      ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stacked) ...[
            head,
            const SizedBox(height: AppSpacing.xs),
            badge,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: head),
                const SizedBox(width: AppSpacing.sm),
                badge,
              ],
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.content,
            style: theme.textTheme.bodyLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            categoryPath(l10n, item.questionType, item.categoryName),
            style: secondary,
          ),
        ],
      ),
    );
  }
}

/// Neutral box (surfaceContainerHighest, radius small) replacing the list
/// in the pending, empty and error states. A live region, so the state
/// that replaces the skeleton is announced.
class _StatusBox extends StatelessWidget {
  const _StatusBox({
    required this.icon,
    required this.title,
    required this.body,
    this.error = false,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool error;
  final String? actionLabel;

  /// `null` with an [actionLabel] = disabled (a recheck is running).
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final actionLabel = this.actionLabel;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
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
                color: error ? scheme.error : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    body,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (actionLabel != null)
                    TextButton.icon(
                      onPressed: onAction,
                      icon: const Icon(Icons.refresh),
                      label: Text(actionLabel),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two skeleton candidate cards (bars 210×14, 290×16, 120×12 on a 296 dp
/// content width).
class _LoadingCards extends StatelessWidget {
  const _LoadingCards();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).similarLoadingSemantics,
      child: const ExcludeSemantics(
        child: Column(
          children: [
            _CardSkeleton(),
            SizedBox(height: AppSpacing.sm),
            _CardSkeleton(),
          ],
        ),
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBar(widthFactor: 0.7),
            SizedBox(height: AppSpacing.sm),
            SkeletonBar(widthFactor: 0.95, height: 16),
            SizedBox(height: AppSpacing.sm),
            SkeletonBar(widthFactor: 0.4, height: 12),
          ],
        ),
      ),
    );
  }
}
