import 'package:material_ui/material_ui.dart';

import '../../../domain/models/question.dart';
import '../../../domain/models/repeated_question.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/inline_message_card.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_message.dart';
import '../../core/widgets/tappable_card.dart';
import '../view_models/repeated_question_detail_view_model.dart';

/// Opens screen 09 for an item; completes with `true` when it changed.
typedef OpenCategoryQuestion = Future<bool> Function(CategoryQuestion item);

/// Text scale above which the rating badge moves under the company lines.
const _stackHeadScale = 1.3;

/// Screen 12: one category's questions across companies. Pops with `true`
/// when something changed (11 refetches).
class RepeatedQuestionDetailScreen extends StatelessWidget {
  const RepeatedQuestionDetailScreen({
    super.key,
    required this.viewModel,
    required this.onOpenQuestion,
  });

  final RepeatedQuestionDetailViewModel viewModel;
  final OpenCategoryQuestion onOpenQuestion;

  Future<void> _open(CategoryQuestion item) async {
    final changed = await onOpenQuestion(item);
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
          appBar: AppBar(
            title: Text(
              viewModel.categoryName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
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
          title: l10n.categoryNotFoundTitle,
          body: l10n.detailNotFoundBody,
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
    if (viewModel.loaded && viewModel.questions.isEmpty) {
      return RefreshIndicator(
        onRefresh: load.execute,
        child: ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.forum_outlined,
            title: l10n.categoryEmptyTitle,
            body: l10n.categoryEmptyBody,
            action: FilledButton.tonal(
              onPressed: () => _close(context),
              child: Text(l10n.backToRepeated),
            ),
          ),
        ),
      );
    }

    final questions = viewModel.questions;
    return RefreshIndicator(
      onRefresh: load.execute,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _Summary(
              typeLabel: viewModel.questionType.label(l10n),
              summary: viewModel.summary,
            ),
          ),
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
                  l10n.categoryQuestionsSection,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                    itemCount: questions.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = questions[index];
                      return CategoryQuestionCard(
                        key: ValueKey(item.questionId),
                        item: item,
                        onTap: () => _open(item),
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

/// "{type} 카테고리" + companies / questions / average (merged semantics).
class _Summary extends StatelessWidget {
  const _Summary({required this.typeLabel, required this.summary});

  final String typeLabel;
  final CategorySummary? summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final summary = this.summary;
    final typeLine = Text(
      l10n.categoryTypeLine(typeLabel),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: summary == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                typeLine,
                const SizedBox(height: AppSpacing.sm),
                const ExcludeSemantics(
                  child: SkeletonBar(
                    widthFactor: 0.7,
                    height: AppSizes.badgeHeight,
                  ),
                ),
              ],
            )
          : Semantics(
              container: true,
              excludeSemantics: true,
              label: l10n.categorySummarySemantics(
                typeLabel,
                summary.companyCount,
                summary.questionCount,
                summary.averageRating.display,
                ratingLabel(l10n, summary.averageRating.rounded),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  typeLine,
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      RepeatBadge(companyCount: summary.companyCount),
                      Text(
                        l10n.questionCount(summary.questionCount),
                        style: secondary,
                      ),
                      Text(l10n.averageRatingLabel, style: secondary),
                      RatingBadge.average(average: summary.averageRating),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

/// One question: company · position, round · date, rating, question (3
/// lines), optional category line, answer preview (2 lines).
class CategoryQuestionCard extends StatelessWidget {
  const CategoryQuestionCard({
    super.key,
    required this.item,
    required this.onTap,
    this.category,
  });

  final CategoryQuestion item;
  final VoidCallback onTap;

  /// "{type} › {name}" under the question, for a similar-question group's
  /// members (they can come from different categories; handoff 16 C).
  final ({QuestionType type, String name})? category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final answer = item.answer;
    final stacked = MediaQuery.textScalerOf(context).scale(1) > _stackHeadScale;

    final companyLines = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: item.companyName,
            style: theme.textTheme.titleSmall,
            children: [TextSpan(text: ' · ${item.position}', style: secondary)],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          l10n.roundDateLine(
            item.round,
            formatDateWithWeekday(item.interviewedAt, locale),
          ),
          style: secondary,
        ),
      ],
    );
    final badge = RatingBadge(rating: item.rating);
    final category = this.category;
    final date = formatDateForSemantics(item.interviewedAt, locale);

    return TappableCard(
      semanticsLabel: category == null
          ? l10n.categoryQuestionSemantics(
              item.companyName,
              item.position,
              item.round,
              date,
              item.content,
              item.rating,
              ratingLabel(l10n, item.rating),
              answer ?? l10n.noAnswer,
            )
          : l10n.groupMemberSemantics(
              item.companyName,
              item.position,
              item.round,
              date,
              item.content,
              category.type.label(l10n),
              category.name,
              item.rating,
              ratingLabel(l10n, item.rating),
              answer ?? l10n.noAnswer,
            ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stacked) ...[
            companyLines,
            const SizedBox(height: AppSpacing.xs),
            badge,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: companyLines),
                const SizedBox(width: AppSpacing.sm),
                badge,
              ],
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.content,
            style: theme.textTheme.titleMedium,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (category != null)
            Text(
              categoryPath(l10n, category.type, category.name),
              style: secondary,
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            answer ?? l10n.answerNotWritten,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            maxLines: answer == null ? 1 : 2,
            overflow: TextOverflow.ellipsis,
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
