import 'package:material_ui/material_ui.dart';

import '../../../domain/models/interview.dart';
import '../../../domain/models/interview_context.dart';
import '../../../domain/models/question.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_outcome.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/inline_message_card.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_message.dart';
import '../view_models/interview_detail_view_model.dart';
import 'expandable_review.dart';
import 'question_card.dart';

enum _MenuAction { delete }

/// Opens form 08 in edit mode; [focusReview] when opened from "후기 쓰기".
typedef EditInterview = Future<FormOutcome<Interview>?> Function(
  Interview interview, {
  required bool focusReview,
});

/// Opens form 10 in create mode for this interview.
typedef AddQuestion = Future<FormOutcome<Question>?> Function(
  InterviewContext context,
);

/// Opens screen 09. [sequence] is the interview's questions in order (pager
/// and preloaded data). Completes with `true` when 09 changed something.
typedef OpenQuestion = Future<bool> Function(
  Question question,
  List<Question> sequence,
  InterviewContext context,
);

/// Screen 07: 면접 상세. Pops with an [InterviewDetailOutcome].
class InterviewDetailScreen extends StatelessWidget {
  const InterviewDetailScreen({
    super.key,
    required this.viewModel,
    required this.onEditInterview,
    required this.onAddQuestion,
    required this.onOpenQuestion,
  });

  final InterviewDetailViewModel viewModel;
  final EditInterview onEditInterview;
  final AddQuestion onAddQuestion;
  final OpenQuestion onOpenQuestion;

  void _close(BuildContext context) =>
      Navigator.of(context).pop(viewModel.outcome);

  void _showSnackBar(
    BuildContext context,
    String message, {
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _edit(
    BuildContext context,
    Interview interview, {
    bool focusReview = false,
  }) async {
    final outcome = await onEditInterview(interview, focusReview: focusReview);
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (outcome) {
      case FormSaved(:final value):
        viewModel.applyEditedInterview(value);
        _showSnackBar(context, l10n.interviewUpdated);
      case FormTargetMissing():
        await viewModel.loadAll();
      case FormDeleted() || null:
        break;
    }
  }

  Future<void> _addQuestion(BuildContext context) async {
    final questionContext = viewModel.questionContext;
    if (questionContext == null) return;
    final outcome = await onAddQuestion(questionContext);
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (outcome) {
      case FormSaved(:final value):
        viewModel.addQuestion(value);
        _showSnackBar(context, l10n.questionCreated);
      case FormTargetMissing():
        await viewModel.loadAll();
      case FormDeleted() || null:
        break;
    }
  }

  Future<void> _openQuestion(BuildContext context, Question question) async {
    final questionContext = viewModel.questionContext;
    if (questionContext == null) return;
    final changed = await onOpenQuestion(
      question,
      viewModel.questions.toList(growable: false),
      questionContext,
    );
    if (changed) {
      viewModel.markChanged();
      await viewModel.loadQuestions.execute();
    }
  }

  Future<void> _confirmDelete(BuildContext context, Interview interview) async {
    final l10n = AppLocalizations.of(context);
    final company = viewModel.companyName;
    final count = viewModel.questionsLoaded ? viewModel.questions.length : 0;
    final body = company == null
        ? l10n.deleteInterviewDialogBody(interview.round)
        : count == 0
        ? l10n.deleteInterviewNoQuestionsBody(company, interview.round)
        : l10n.deleteInterviewWithQuestionsBody(
            company,
            interview.round,
            count,
          );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteInterviewDialogTitle),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) await _delete(context);
  }

  Future<void> _delete(BuildContext context) async {
    await viewModel.delete.execute();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (viewModel.delete.result) {
      case Ok():
        Navigator.of(context).pop(InterviewDetailOutcome.deleted);
      case Error():
        _showSnackBar(
          context,
          l10n.deleteFailed,
          action: SnackBarAction(
            label: l10n.retry,
            onPressed: () => _delete(context),
          ),
        );
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        viewModel,
        viewModel.load,
        viewModel.loadQuestions,
        viewModel.delete,
      ]),
      builder: (context, _) => PopScope<InterviewDetailOutcome>(
        canPop: viewModel.outcome == InterviewDetailOutcome.unchanged,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _close(context);
        },
        child: _buildScaffold(context),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final interview = viewModel.interview;

    if (viewModel.isNotFound) {
      return Scaffold(
        appBar: AppBar(),
        body: ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.error_outline,
            tone: StateMessageTone.error,
            title: l10n.interviewNotFoundTitle,
            body: l10n.detailNotFoundBody,
            action: FilledButton(
              onPressed: () => _close(context),
              child: Text(l10n.goBack),
            ),
          ),
        ),
      );
    }

    if (interview == null && viewModel.load.error) {
      return Scaffold(
        appBar: AppBar(),
        body: ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.error_outline,
            tone: StateMessageTone.error,
            title: l10n.interviewsErrorTitle,
            body: l10n.networkErrorBody,
            action: FilledButton.icon(
              onPressed: viewModel.loadAll,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        actions: interview == null
            ? null
            : [
                IconButton(
                  onPressed: () => _edit(context, interview),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.editInterview,
                ),
                PopupMenuButton<_MenuAction>(
                  icon: const Icon(Icons.more_vert),
                  tooltip: l10n.moreActions,
                  enabled: !viewModel.delete.running,
                  onSelected: (_) => _confirmDelete(context, interview),
                  itemBuilder: (context) {
                    final error = Theme.of(context).colorScheme.error;
                    return [
                      PopupMenuItem<_MenuAction>(
                        value: _MenuAction.delete,
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: error),
                            const SizedBox(width: AppSpacing.md),
                            Text(l10n.delete, style: TextStyle(color: error)),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ],
      ),
      floatingActionButton: interview == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _addQuestion(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addQuestion),
            ),
      body: RefreshIndicator(
        onRefresh: viewModel.loadAll,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: interview == null
                      ? const _HeaderSkeleton()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Header(
                              interview: interview,
                              companyName: viewModel.companyName,
                              position: viewModel.position,
                            ),
                            _ReviewSection(
                              review: interview.review,
                              onWriteReview: () =>
                                  _edit(context, interview, focusReview: true),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _SectionHeader(
                count:
                    viewModel.questionsLoaded && viewModel.questions.isNotEmpty
                    ? viewModel.questions.length
                    : null,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: _questionsSliver(context),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.fabClearance),
            ),
          ],
        ),
      ),
    );
  }

  Widget _questionsSliver(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final questions = viewModel.questions;
    if (viewModel.questionsLoaded && questions.isNotEmpty) {
      return SliverList.separated(
        itemCount: questions.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final question = questions[index];
          return QuestionCard(
            key: ValueKey(question.id),
            question: question,
            onTap: () => _openQuestion(context, question),
          );
        },
      );
    }
    if (viewModel.questionsLoaded) {
      return SliverToBoxAdapter(
        child: InlineEmptyCard(
          icon: Icons.forum_outlined,
          title: l10n.questionsEmptyTitle,
          body: l10n.questionsEmptyBody,
        ),
      );
    }
    if (viewModel.loadQuestions.error && !viewModel.loadQuestions.running) {
      return SliverToBoxAdapter(
        child: InlineErrorCard(
          title: l10n.questionsErrorTitle,
          onRetry: viewModel.loadQuestions.execute,
        ),
      );
    }
    return SliverToBoxAdapter(
      child: Semantics(
        label: l10n.questionsLoadingSemantics,
        child: const ExcludeSemantics(
          child: Column(
            children: [
              _QuestionCardSkeleton(),
              SizedBox(height: AppSpacing.sm),
              _QuestionCardSkeleton(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Company · position, "{round}차 면접", format · date/time (merged).
class _Header extends StatelessWidget {
  const _Header({
    required this.interview,
    required this.companyName,
    required this.position,
  });

  final Interview interview;
  final String? companyName;
  final String? position;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final locale = Localizations.localeOf(context).toLanguageTag();
    final format = interview.format.label(l10n);
    final company = companyName;
    final spokenDateTime = formatDateTimeForSemantics(
      interview.interviewedAt,
      locale,
    );
    return Semantics(
      container: true,
      header: true,
      excludeSemantics: true,
      label: company == null
          ? l10n.interviewHeaderSemanticsNoCompany(
              interview.round,
              format,
              spokenDateTime,
            )
          : l10n.interviewHeaderSemantics(
              company,
              position ?? '',
              interview.round,
              format,
              spokenDateTime,
            ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (company != null) ...[
              Text(
                joinWithDots([company, position]),
                style: secondary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(
              l10n.roundTitle(interview.round),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.interviewMeta(
                format,
                formatDateTimeWithWeekday(interview.interviewedAt, locale),
              ),
              style: secondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.review, required this.onWriteReview});

  final String? review;
  final VoidCallback onWriteReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final review = this.review;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.reviewSectionTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (review != null)
            ExpandableReview(text: review)
          else ...[
            Text(
              l10n.reviewEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            TextButton(onPressed: onWriteReview, child: Text(l10n.writeReview)),
          ],
        ],
      ),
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
            text: l10n.questionsSectionTitle,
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

class _HeaderSkeleton extends StatelessWidget {
  const _HeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).interviewsLoadingSemantics,
      child: const ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBar(widthFactor: 0.6),
              SizedBox(height: AppSpacing.sm),
              SkeletonBar(widthFactor: 0.4, height: 28),
              SizedBox(height: AppSpacing.sm),
              SkeletonBar(widthFactor: 0.5),
              SizedBox(height: AppSpacing.xl),
              SkeletonBar(widthFactor: 0.3, height: 18),
              SizedBox(height: AppSpacing.sm),
              SkeletonBar(widthFactor: 1),
              SizedBox(height: AppSpacing.xs),
              SkeletonBar(widthFactor: 0.8),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionCardSkeleton extends StatelessWidget {
  const _QuestionCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const CardSkeleton(
      children: [
        SkeletonBar(widthFactor: 0.4, height: 12),
        SizedBox(height: AppSpacing.sm),
        SkeletonBar(widthFactor: 0.9, height: 18),
        SizedBox(height: AppSpacing.sm),
        SkeletonBar(widthFactor: 0.25, height: AppSizes.badgeHeight),
      ],
    );
  }
}
