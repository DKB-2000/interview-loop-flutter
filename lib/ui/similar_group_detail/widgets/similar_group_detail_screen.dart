import 'package:material_ui/material_ui.dart';

import '../../../domain/models/similar_group.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/inline_message_card.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_message.dart';
import '../../repeated_question_detail/widgets/repeated_question_detail_screen.dart';
import '../view_models/similar_group_detail_view_model.dart';

/// Opens screen 09 for a member; completes with `true` when it changed.
typedef OpenGroupMember = Future<bool> Function(SimilarGroupMember member);

/// Similar-question group detail (`/similar-groups/:groupId`, handoff 16
/// C): 12's layout with the representative question as the summary and a
/// category line on each card. Pops with `true` when something changed or
/// the group was gone (11 refetches).
class SimilarGroupDetailScreen extends StatelessWidget {
  const SimilarGroupDetailScreen({
    super.key,
    required this.viewModel,
    required this.onOpenMember,
  });

  final SimilarGroupDetailViewModel viewModel;
  final OpenGroupMember onOpenMember;

  Future<void> _open(SimilarGroupMember member) async {
    final changed = await onOpenMember(member);
    if (changed) await viewModel.refreshAfterChange();
  }

  void _close(BuildContext context) => Navigator.of(context).pop(true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.load]),
      builder: (context, _) => PopScope<bool>(
        canPop: !viewModel.changed,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) Navigator.of(context).pop(viewModel.changed);
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.similarGroupTitle)),
          body: _buildBody(context, l10n),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    final load = viewModel.load;
    if (viewModel.isNotFound) {
      return ScrollableStateMessage(
        child: StateMessage(
          icon: Icons.error_outline,
          tone: StateMessageTone.error,
          title: l10n.similarGroupNotFoundTitle,
          body: l10n.similarGroupNotFoundBody,
          action: FilledButton(
            onPressed: () => _close(context),
            child: Text(l10n.backToRepeated),
          ),
        ),
      );
    }
    if (!viewModel.loaded && load.error && !load.running) {
      return ScrollableStateMessage(
        child: StateMessage(
          icon: Icons.error_outline,
          tone: StateMessageTone.error,
          title: l10n.questionsErrorTitle,
          body: l10n.networkErrorBody,
          action: FilledButton.icon(
            onPressed: load.execute,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ),
      );
    }
    if (viewModel.loaded && viewModel.members.isEmpty) {
      return RefreshIndicator(
        onRefresh: load.execute,
        child: ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.forum_outlined,
            title: l10n.similarGroupEmptyTitle,
            body: l10n.similarGroupEmptyBody,
            action: FilledButton.tonal(
              onPressed: () => _close(context),
              child: Text(l10n.backToRepeated),
            ),
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final members = viewModel.members;
    return RefreshIndicator(
      onRefresh: load.execute,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _Summary(group: viewModel.group)),
          const SliverToBoxAdapter(child: Divider(height: 1)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.similarGroupMembersSection,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            sliver: viewModel.loaded
                ? SliverList.separated(
                    itemCount: members.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final member = members[index];
                      return CategoryQuestionCard(
                        key: ValueKey(member.question.questionId),
                        item: member.question,
                        category: (
                          type: member.questionType,
                          name: member.categoryName,
                        ),
                        onTap: () => _open(member),
                      );
                    },
                  )
                : SliverToBoxAdapter(
                    child: Semantics(
                      label: l10n.questionsLoadingSemantics,
                      child: const ExcludeSemantics(
                        child: Column(
                          children: [
                            _ItemSkeleton(),
                            SizedBox(height: AppSpacing.sm),
                            _ItemSkeleton(),
                            SizedBox(height: AppSpacing.sm),
                            _ItemSkeleton(),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Representative question, stats (merged semantics) and the candidate
/// notice.
class _Summary extends StatelessWidget {
  const _Summary({required this.group});

  final SimilarGroup? group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final group = this.group;
    final average = group?.averageRating;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (group == null)
            const ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBar(widthFactor: 0.9, height: 18),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBar(widthFactor: 0.7, height: AppSizes.badgeHeight),
                ],
              ),
            )
          else
            Semantics(
              container: true,
              excludeSemantics: true,
              label: [
                group.representativeContent,
                l10n.similarGroupSummaryStats(
                  group.companyCount,
                  group.questionCount,
                ),
                if (average != null)
                  l10n.similarGroupSummaryRating(
                    average.display,
                    ratingLabel(l10n, average.rounded),
                  ),
              ].join('. '),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.representativeContent,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      RepeatBadge(companyCount: group.companyCount),
                      Text(
                        l10n.questionCount(group.questionCount),
                        style: secondary,
                      ),
                      if (average != null) ...[
                        Text(l10n.averageRatingLabel, style: secondary),
                        RatingBadge.average(average: average),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.info_outline,
                  size: AppIconSize.inBadge,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(l10n.similarGroupsNotice, style: secondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemSkeleton extends StatelessWidget {
  const _ItemSkeleton();

  @override
  Widget build(BuildContext context) {
    return const CardSkeleton(
      children: [
        SkeletonBar(widthFactor: 0.55, height: 16),
        SizedBox(height: AppSpacing.xs),
        SkeletonBar(widthFactor: 0.4, height: 12),
        SizedBox(height: AppSpacing.md),
        SkeletonBar(widthFactor: 0.9, height: 18),
        SizedBox(height: AppSpacing.sm),
        SkeletonBar(widthFactor: 0.7),
      ],
    );
  }
}
