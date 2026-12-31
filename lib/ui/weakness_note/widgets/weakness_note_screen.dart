import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/weakness_note.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/choice_sheet.dart';
import '../../core/widgets/dropdown_chip.dart';
import '../../core/widgets/filtered_empty.dart';
import '../../core/widgets/inline_message_card.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_message.dart';
import '../view_models/weakness_note_view_model.dart';
import 'weakness_note_card.dart';

/// Screen 13: 약점 노트 (tab 3), the prep checklist of questions rated 1–2.
class WeaknessNoteScreen extends StatefulWidget {
  const WeaknessNoteScreen({
    super.key,
    required this.viewModel,
    required this.onOpenQuestion,
    required this.onGoToApplications,
  });

  final WeaknessNoteViewModel viewModel;

  /// Opens 09; completes when it closes.
  final Future<void> Function(WeaknessNote note) onOpenQuestion;
  final VoidCallback onGoToApplications;

  @override
  State<WeaknessNoteScreen> createState() => _WeaknessNoteScreenState();
}

class _WeaknessNoteScreenState extends State<WeaknessNoteScreen> {
  /// Long enough for TalkBack users to reach 실행 취소 (handoff 13).
  static const _snackBarDuration = Duration(seconds: 10);

  /// Characters of the question quoted in the SnackBar.
  static const _quoteLength = 10;

  WeaknessNoteViewModel get _viewModel => widget.viewModel;

  Offset? _pointer;
  Offset? _togglePointer;
  Timer? _doubleTapTimer;

  @override
  void dispose() {
    _doubleTapTimer?.cancel();
    super.dispose();
  }

  /// Whether this tap is the second half of a double tap on a toggle whose
  /// card just left the list: the next card has moved under the finger, and
  /// it must not be marked (or opened) by accident.
  bool _isStrayTap() {
    final pointer = _pointer;
    final toggled = _togglePointer;
    return (_doubleTapTimer?.isActive ?? false) &&
        pointer != null &&
        toggled != null &&
        (pointer - toggled).distance < kDoubleTapTouchSlop;
  }

  void _onToggle(WeaknessNote note) {
    final leavesList = _viewModel.filter != PrepFilter.all;
    if (leavesList && _isStrayTap()) return;
    _togglePointer = _pointer;
    _pointer = null; // A screen reader's tap has no pointer event.
    _doubleTapTimer?.cancel();
    _doubleTapTimer = Timer(kDoubleTapTimeout, () {});
    _setPrepared(note, prepared: !note.prepared).ignore();
  }

  Future<void> _setPrepared(
    WeaknessNote note, {
    required bool prepared,
    bool undoing = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final saved = _viewModel.setPrepared(
      note.question.questionId,
      prepared: prepared,
    );
    if (!undoing) {
      final quote = _quote(note.question.content);
      _showSnackBar(
        prepared ? l10n.movedToPrepared(quote) : l10n.movedToTodo(quote),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () =>
              _setPrepared(note, prepared: !prepared, undoing: true),
        ),
      );
    }
    final failure = await saved;
    if (!mounted) return;
    switch (failure) {
      case null:
        break;
      case PrepareQuestionGone():
        _showSnackBar(l10n.questionGone);
      case PrepareNotSaved(:final attempted):
        _showSnackBar(
          l10n.saveFailed,
          action: SnackBarAction(
            label: l10n.retry,
            onPressed: () => _setPrepared(note, prepared: attempted),
          ),
        );
    }
  }

  /// The start of the question on one line, with "…" when it is cut.
  static String _quote(String content) {
    final text = content.trim().replaceAll(RegExp(r'\s+'), ' ').characters;
    return text.length <= _quoteLength
        ? text.string
        : '${text.take(_quoteLength).string.trimRight()}…';
  }

  /// Replaces every SnackBar, including queued ones: after quick taps only
  /// the last message matters.
  void _showSnackBar(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        action == null
            ? SnackBar(content: Text(message))
            : SnackBar(
                content: Text(message),
                action: action,
                duration: _snackBarDuration,
                persist: false,
              ),
      );
  }

  Future<void> _open(WeaknessNote note) async {
    if (_isStrayTap()) return;
    await widget.onOpenQuestion(note);
    // The rating may have changed, here or in a screen opened from there.
    if (mounted) await _viewModel.refresh();
  }

  Future<void> _pickSort() async {
    final l10n = AppLocalizations.of(context);
    final index = await showChoiceSheet(
      context: context,
      title: l10n.sortSheetTitle,
      options: [for (final sort in WeaknessSort.values) _sortLabel(l10n, sort)],
      selectedIndex: _viewModel.sort.index,
    );
    if (index != null) _viewModel.selectSort(WeaknessSort.values[index]);
  }

  static String _sortLabel(AppLocalizations l10n, WeaknessSort sort) =>
      switch (sort) {
        WeaknessSort.mostRepeated => l10n.weaknessSortMostRepeated,
        WeaknessSort.lowestRating => l10n.weaknessSortLowestRating,
        WeaknessSort.mostRecent => l10n.weaknessSortMostRecent,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).navWeaknessNote)),
      body: Listener(
        onPointerDown: (event) => _pointer = event.position,
        child: ListenableBuilder(
          listenable: Listenable.merge([_viewModel, _viewModel.load]),
          builder: (context, _) => RefreshIndicator(
            onRefresh: _viewModel.refresh,
            child: _buildBody(context),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = _viewModel;
    if (vm.load.error && !vm.load.running) {
      return ScrollableStateMessage(
        child: StateMessage(
          icon: Icons.error_outline,
          tone: StateMessageTone.error,
          title: l10n.weaknessErrorTitle,
          body: l10n.networkErrorBody,
          action: FilledButton.icon(
            onPressed: vm.refresh,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ),
      );
    }
    if (!vm.loaded) return const _LoadingSkeleton();
    if (vm.isEmpty) {
      return ScrollableStateMessage(
        child: StateMessage(
          icon: Icons.flag_outlined,
          title: l10n.weaknessEmptyTitle,
          body: l10n.weaknessEmptyBody,
          action: FilledButton.tonal(
            onPressed: widget.onGoToApplications,
            child: Text(l10n.goToApplications),
          ),
        ),
      );
    }

    final items = vm.visibleItems;
    final sortLabel = _sortLabel(l10n, vm.sort);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: _SummaryCard(total: vm.total, done: vm.doneCount),
        ),
        SliverToBoxAdapter(child: _FilterSegments(viewModel: vm)),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: vm.filter == PrepFilter.todo
                  ? FilteredEmpty(
                      title: l10n.weaknessAllDoneTitle,
                      body: l10n.weaknessAllDoneBody,
                      actions: [
                        OutlinedButton(
                          onPressed: () => vm.selectFilter(PrepFilter.done),
                          child: Text(l10n.showPrepared),
                        ),
                      ],
                    )
                  : FilteredEmpty(title: l10n.weaknessNoPreparedTitle),
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            sliver: SliverToBoxAdapter(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: DropdownChip(
                  label: sortLabel,
                  semanticsLabel: l10n.sortSemantics(sortLabel),
                  icon: Icons.sort,
                  selected: false,
                  onPressed: _pickSort,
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
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final note = items[index];
                return WeaknessNoteCard(
                  key: ValueKey(note.question.questionId),
                  note: note,
                  today: vm.today,
                  onTap: () => _open(note),
                  onToggle: () => _onToggle(note),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// "6개 중 2개 준비 완료" with a progress bar (handoff 13 item 3), read as one
/// node.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.total, required this.done});

  static const double _trackOpacity = 0.2;

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    final progress = done == total
        ? l10n.weaknessAllPrepared(total)
        : l10n.weaknessProgress(total, done);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: l10n.weaknessSummarySemantics(progress),
      // Rounded down: 100 % only when everything is done.
      value: '${done * 100 ~/ total}%',
      hint: l10n.weaknessRuleNote,
      child: Card.filled(
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        color: theme.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.weaknessSummaryTitle,
                style: theme.textTheme.titleSmall?.copyWith(color: color),
              ),
              Text(
                progress,
                style: theme.textTheme.titleMedium?.copyWith(color: color),
              ),
              LinearProgressIndicator(
                value: done / total,
                minHeight: AppSizes.progressBarHeight,
                color: color,
                backgroundColor: color.withValues(alpha: _trackOpacity),
                borderRadius: BorderRadius.circular(
                  AppSizes.progressBarHeight / 2,
                ),
              ),
              Text(
                l10n.weaknessRuleNote,
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "준비 전 4 · 준비 완료 2 · 전체 6". With large text the segments do not fit
/// and become chips; in between, they scroll sideways.
class _FilterSegments extends StatelessWidget {
  const _FilterSegments({required this.viewModel});

  /// Largest scaled 14 sp label that stays a SegmentedButton (handoff 13).
  static const double _segmentLabelSize = 14;
  static const double _maxSegmentLabelSize = 20;

  final WeaknessNoteViewModel viewModel;

  String _label(AppLocalizations l10n, PrepFilter filter) => switch (filter) {
    PrepFilter.todo => l10n.weaknessFilterTodo(viewModel.todoCount),
    PrepFilter.done => l10n.weaknessFilterDone(viewModel.doneCount),
    PrepFilter.all => l10n.weaknessFilterAll(viewModel.total),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asChips =
        MediaQuery.textScalerOf(context).scale(_segmentLabelSize) >
        _maxSegmentLabelSize;
    return Semantics(
      container: true,
      label: l10n.weaknessFilterLabel,
      child: asChips
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final filter in PrepFilter.values)
                    ChoiceChip(
                      label: Text(_label(l10n, filter)),
                      selected: viewModel.filter == filter,
                      onSelected: (_) => viewModel.selectFilter(filter),
                    ),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth - 2 * AppSpacing.lg,
                  ),
                  child: SegmentedButton<PrepFilter>(
                    // The built-in check brings its own wide padding, and
                    // "준비 완료 2" would not fit on a 360 dp screen.
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                    ),
                    segments: [
                      for (final filter in PrepFilter.values)
                        ButtonSegment(
                          value: filter,
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: AppSpacing.xs,
                            children: [
                              if (viewModel.filter == filter)
                                const Icon(
                                  Icons.check,
                                  size: AppIconSize.inButton,
                                ),
                              Text(_label(l10n, filter)),
                            ],
                          ),
                        ),
                    ],
                    selected: {viewModel.filter},
                    onSelectionChanged: (selection) =>
                        viewModel.selectFilter(selection.single),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Frame 6.
class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).weaknessLoadingSemantics,
      child: const ExcludeSemantics(
        child: SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            children: [
              CardSkeleton(
                children: [
                  SkeletonBar(widthFactor: 0.5),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBar(widthFactor: 0.6, height: 20),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBar(
                    widthFactor: 1,
                    height: AppSizes.progressBarHeight,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              SkeletonBar(
                widthFactor: 1,
                height: AppSizes.segmentSkeletonHeight,
              ),
              SizedBox(height: AppSpacing.md),
              _CardSkeleton(),
              SizedBox(height: AppSpacing.md),
              _CardSkeleton(),
              SizedBox(height: AppSpacing.md),
              _CardSkeleton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const CardSkeleton(
      children: [
        SkeletonBar(widthFactor: 0.85, height: 18),
        SizedBox(height: AppSpacing.sm),
        SkeletonBar(widthFactor: 0.5, height: AppSizes.badgeHeight),
        SizedBox(height: AppSpacing.sm),
        SkeletonBar(widthFactor: 0.65, height: 12),
      ],
    );
  }
}
