import 'package:material_ui/material_ui.dart';

import '../../../domain/models/interview_context.dart';
import '../../../domain/models/question.dart';
import '../../../domain/models/similar_question.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_outcome.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_message.dart';
import '../view_models/question_detail_view_model.dart';
import 'similar_questions_section.dart';

enum _MenuAction { delete }

/// Opens form 10 in edit mode; [focusAnswer] when opened from "답변 쓰기".
typedef EditQuestion = Future<FormOutcome<Question>?> Function(
  Question question,
  InterviewContext context, {
  required bool focusAnswer,
});

/// Opens screen 12 for a category. Completes with `true` when something
/// changed there.
typedef OpenCategory = Future<bool> Function(Question question);

/// Opens screen 09 for a similar candidate (no pager). Completes with
/// `true` when something changed there.
typedef OpenSimilarQuestion = Future<bool> Function(SimilarQuestion item);

/// Text scale above which the pager buttons become icon-only.
const _compactPagerScale = 1.5;

/// Screen 09: 질문 기록 상세 (read-only). Pops with `true` when the question
/// was edited or deleted.
class QuestionDetailScreen extends StatelessWidget {
  const QuestionDetailScreen({
    super.key,
    required this.viewModel,
    required this.onEditQuestion,
    required this.onOpenCategory,
    required this.onOpenSimilar,
  });

  final QuestionDetailViewModel viewModel;
  final EditQuestion onEditQuestion;
  final OpenCategory onOpenCategory;
  final OpenSimilarQuestion onOpenSimilar;

  void _close(BuildContext context) =>
      Navigator.of(context).pop(viewModel.changed);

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
    Question question, {
    bool focusAnswer = false,
  }) async {
    final outcome = await onEditQuestion(
      question,
      viewModel.interviewContext,
      focusAnswer: focusAnswer,
    );
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (outcome) {
      case FormSaved(:final value):
        viewModel.applyEdited(value);
        _showSnackBar(context, l10n.savedSnack);
      case FormTargetMissing():
        await viewModel.load.execute();
      case FormDeleted() || null:
        break;
    }
  }

  Future<void> _openCategory(BuildContext context, Question question) async {
    final changed = await onOpenCategory(question);
    if (changed) await viewModel.refreshAfterChange();
  }

  Future<void> _openSimilar(SimilarQuestion item) async {
    final changed = await onOpenSimilar(item);
    if (changed) await viewModel.refreshAfterChange();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteQuestionDialogTitle),
        content: Text(l10n.deleteQuestionDialogBody),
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
        _showSnackBar(context, l10n.questionDeleted);
        Navigator.of(context).pop(true);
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
        viewModel.delete,
      ]),
      builder: (context, _) => PopScope<bool>(
        canPop: !viewModel.changed,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _close(context);
        },
        child: _buildScaffold(context),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final question = viewModel.question;
    final title = Text(l10n.questionDetailTitle);

    if (viewModel.isNotFound) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.error_outline,
            tone: StateMessageTone.error,
            title: l10n.questionNotFoundTitle,
            body: l10n.detailNotFoundBody,
            action: FilledButton(
              onPressed: () => _close(context),
              child: Text(l10n.goBack),
            ),
          ),
        ),
      );
    }

    if (question == null && viewModel.load.error) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.error_outline,
            tone: StateMessageTone.error,
            title: l10n.questionsErrorTitle,
            body: l10n.networkErrorBody,
            action: FilledButton.icon(
              onPressed: viewModel.load.execute,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: title,
        actions: question == null
            ? null
            : [
                IconButton(
                  onPressed: () => _edit(context, question),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.editQuestion,
                ),
                PopupMenuButton<_MenuAction>(
                  icon: const Icon(Icons.more_vert),
                  tooltip: l10n.moreActions,
                  enabled: !viewModel.delete.running,
                  onSelected: (_) => _confirmDelete(context),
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
      bottomNavigationBar: viewModel.hasPager
          ? _PagerBar(
              position: viewModel.position ?? 1,
              total: viewModel.total,
              onPrevious: viewModel.hasPrevious ? viewModel.showPrevious : null,
              onNext: viewModel.hasNext ? viewModel.showNext : null,
            )
          : null,
      body: question == null
          ? const _DetailSkeleton()
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                _QuestionBody(
                  question: question,
                  interviewContext: viewModel.interviewContext,
                  linkCount: viewModel.linkCount,
                  onWriteAnswer: () =>
                      _edit(context, question, focusAnswer: true),
                  onOpenCategory: () => _openCategory(context, question),
                ),
                _ContentColumn(
                  padding: const EdgeInsets.only(top: AppSpacing.xl),
                  child: SimilarQuestionsSection(
                    viewModel: viewModel.similar,
                    onOpen: _openSimilar,
                  ),
                ),
              ],
            ),
    );
  }
}

class _QuestionBody extends StatelessWidget {
  const _QuestionBody({
    required this.question,
    required this.interviewContext,
    required this.linkCount,
    required this.onWriteAnswer,
    required this.onOpenCategory,
  });

  final Question question;
  final InterviewContext interviewContext;
  final int? linkCount;
  final VoidCallback onWriteAnswer;
  final VoidCallback onOpenCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final labelStyle = theme.textTheme.titleSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final answer = question.answer;
    final linkCount = this.linkCount;

    return _ContentColumn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            joinWithDots([
              interviewContext.companyName,
              l10n.roundTitle(interviewContext.round),
              interviewContext.format?.label(l10n),
              formatDateWithWeekday(interviewContext.interviewedAt, locale),
            ]),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(question.content, style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: AppSpacing.md),
          _CategoryChip(question: question),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.selfRatingLabel, style: labelStyle),
          const SizedBox(height: AppSpacing.sm),
          RatingBadge(rating: question.rating),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.myAnswerLabel, style: labelStyle),
          const SizedBox(height: AppSpacing.sm),
          if (answer != null)
            Text(answer, style: theme.textTheme.bodyLarge)
          else ...[
            Text(
              l10n.answerEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            TextButton(onPressed: onWriteAnswer, child: Text(l10n.writeAnswer)),
          ],
          if (linkCount != null) ...[
            const SizedBox(height: AppSpacing.xl),
            _CategoryLinkCard(
              categoryName: question.categoryName,
              count: linkCount,
              onTap: onOpenCategory,
            ),
          ],
        ],
      ),
    );
  }
}

/// Centered content column: max width 640, side margins `lg`.
class _ContentColumn extends StatelessWidget {
  const _ContentColumn({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;

  /// Extra padding (e.g. the top `xl` of the similar section).
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(
          padding: padding.add(
            const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Display-only chip "{대분류} › {소분류}"; plain text at large scale so
/// the label can wrap.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.question});

  final Question question;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = categoryPath(
      l10n,
      question.questionType,
      question.categoryName,
    );
    final scaled =
        MediaQuery.textScalerOf(context).scale(1) > _compactPagerScale;
    final icon = Icon(
      Icons.category_outlined,
      size: AppIconSize.inButton,
      color: scheme.onSurfaceVariant,
    );
    final style = theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: l10n.categoryChipSemantics(
        question.questionType.label(l10n),
        question.categoryName,
      ),
      child: scaled
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(label, style: style)),
              ],
            )
          : Wrap(
              children: [
                Chip(
                  avatar: icon,
                  label: Text(label, style: style),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
              ],
            ),
    );
  }
}

class _CategoryLinkCard extends StatelessWidget {
  const _CategoryLinkCard({
    required this.categoryName,
    required this.count,
    required this.onTap,
  });

  final String categoryName;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = l10n.categoryLinkTitle(categoryName);
    final body = l10n.categoryLinkBody(count);
    final color = scheme.onTertiaryContainer;
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: '$title. $body. ${l10n.categoryLinkSemanticsSuffix}',
      onTap: onTap,
      child: Material(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.linkCardMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.lg,
                end: AppSpacing.sm,
                top: AppSpacing.md,
                bottom: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(Icons.repeat, color: color),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: color,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          body,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(Icons.chevron_right, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "이전 질문 · {i} / {total} · 다음 질문" (72 dp, top border).
class _PagerBar extends StatelessWidget {
  const _PagerBar({
    required this.position,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final int position;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final compact =
        MediaQuery.textScalerOf(context).scale(1) > _compactPagerScale;
    final previous = compact
        ? IconButton(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
            tooltip: l10n.previousQuestion,
          )
        : TextButton.icon(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
            label: Text(l10n.previousQuestion),
          );
    final next = compact
        ? IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
            tooltip: l10n.nextQuestion,
          )
        : TextButton.icon(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
            iconAlignment: IconAlignment.end,
            label: Text(l10n.nextQuestion),
          );
    return SafeArea(
      top: false,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AppSizes.pagerFooterHeight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            previous,
            Expanded(
              child: Semantics(
                label: l10n.pagerSemantics(position, total),
                excludeSemantics: true,
                child: Text(
                  l10n.pagerPosition(position, total),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            next,
          ],
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).questionsLoadingSemantics,
      child: const ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBar(widthFactor: 0.7, height: 12),
              SizedBox(height: AppSpacing.md),
              SkeletonBar(widthFactor: 1, height: 22),
              SizedBox(height: AppSpacing.xs),
              SkeletonBar(widthFactor: 0.6, height: 22),
              SizedBox(height: AppSpacing.md),
              SkeletonBar(widthFactor: 0.45, height: 32),
              SizedBox(height: AppSpacing.lg),
              SkeletonBar(widthFactor: 0.3, height: AppSizes.badgeHeight),
              SizedBox(height: AppSpacing.lg),
              SkeletonBar(widthFactor: 1),
              SizedBox(height: AppSpacing.xs),
              SkeletonBar(widthFactor: 0.9),
              SizedBox(height: AppSpacing.xs),
              SkeletonBar(widthFactor: 0.5),
            ],
          ),
        ),
      ),
    );
  }
}
