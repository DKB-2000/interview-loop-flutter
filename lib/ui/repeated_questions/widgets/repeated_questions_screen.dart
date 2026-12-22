import 'package:flutter/semantics.dart';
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
import '../view_models/repeated_questions_view_model.dart';

/// Opens screen 12 for a category; completes with `true` when something
/// changed there.
typedef OpenRepeatedCategory = Future<bool> Function(RepeatedCategory item);

/// Screen 11: 반복 질문 (tab 2), one card per category (decisions.md #31).
class RepeatedQuestionsScreen extends StatefulWidget {
  const RepeatedQuestionsScreen({
    super.key,
    required this.viewModel,
    required this.onOpenCategory,
    required this.onGoToApplications,
  });

  final RepeatedQuestionsViewModel viewModel;
  final OpenRepeatedCategory onOpenCategory;
  final VoidCallback onGoToApplications;

  @override
  State<RepeatedQuestionsScreen> createState() =>
      _RepeatedQuestionsScreenState();
}

class _RepeatedQuestionsScreenState extends State<RepeatedQuestionsScreen> {
  final _scrollController = ScrollController();

  RepeatedQuestionsViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _selectFilter(QuestionType? type) async {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    await _viewModel.selectFilter(type);
  }

  Future<void> _open(RepeatedCategory item) async {
    final changed = await widget.onOpenCategory(item);
    if (changed) await _viewModel.load.execute();
  }

  void _setShowSingleCompany(bool value) {
    final l10n = AppLocalizations.of(context);
    final view = View.of(context);
    final direction = Directionality.of(context);
    final single = _viewModel.singleCompany.length;
    _viewModel.setShowSingleCompany(value);
    SemanticsService.sendAnnouncement(
      view,
      value
          ? l10n.singleCompanyShownAnnouncement(single)
          : l10n.singleCompanyHiddenAnnouncement,
      direction,
    ).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navRepeatedQuestions)),
      body: ListenableBuilder(
        listenable: Listenable.merge([_viewModel, _viewModel.load]),
        builder: (context, _) => RefreshIndicator(
          onRefresh: _viewModel.load.execute,
          child: _buildBody(context),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = _viewModel;
    final load = vm.load;
    final failed = load.error && !load.running;

    if (vm.isEmptyAll && !load.running && !failed) {
      return ScrollableStateMessage(
        child: StateMessage(
          icon: Icons.forum_outlined,
          title: l10n.repeatedEmptyTitle,
          body: l10n.repeatedEmptyBody,
          action: FilledButton.tonal(
            onPressed: widget.onGoToApplications,
            child: Text(l10n.goToApplications),
          ),
        ),
      );
    }

    final filters = _FilterChips(
      selected: vm.filter,
      onSelected: _selectFilter,
    );

    if (failed) {
      final error = StateMessage(
        icon: Icons.error_outline,
        tone: StateMessageTone.error,
        title: l10n.repeatedErrorTitle,
        body: l10n.networkErrorBody,
        action: FilledButton.icon(
          onPressed: vm.retry,
          icon: const Icon(Icons.refresh),
          label: Text(l10n.retry),
        ),
      );
      if (vm.filter == null) return ScrollableStateMessage(child: error);
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: filters),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: error),
          ),
        ],
      );
    }

    final showingData = vm.loaded;
    final refiltering = showingData && load.running;
    final visible = vm.visibleItems;

    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: showingData
              ? _Intro(
                  filter: vm.shownFilter,
                  count: visible.length,
                  showSingleCompany: vm.showSingleCompany,
                )
              : const _IntroSkeleton(),
        ),
        SliverToBoxAdapter(child: filters),
        SliverToBoxAdapter(
          child: _SingleCompanySwitch(
            value: vm.showSingleCompany,
            hiddenCount: showingData ? vm.hiddenCount : 0,
            onChanged: _setShowSingleCompany,
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: AppSpacing.xs,
            child: refiltering ? const LinearProgressIndicator() : null,
          ),
        ),
        if (!showingData)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                label: l10n.repeatedLoadingSemantics,
                child: const ExcludeSemantics(
                  child: Column(
                    children: [
                      _CardSkeleton(),
                      SizedBox(height: AppSpacing.md),
                      _CardSkeleton(),
                      SizedBox(height: AppSpacing.md),
                      _CardSkeleton(),
                    ],
                  ),
                ),
              ),
            ),
          )
        else if (visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: _emptyState(context)),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            sliver: _cardList(vm),
          ),
      ],
    );
  }

  /// Empty states with data loaded (handoff 11 frames 4 and 6).
  Widget _emptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = _viewModel;
    final type = vm.shownFilter;
    final single = vm.singleCompany.length;
    final showSingle = FilledButton.tonal(
      onPressed: () => _setShowSingleCompany(true),
      child: Text(l10n.showSingleCompanySwitch),
    );
    if (type == null) {
      // 전체 with only one-company categories (an empty 전체 is the
      // full-screen "no questions" state).
      return StateMessage(
        icon: Icons.forum_outlined,
        title: l10n.repeatedNoMultiTitle,
        body: l10n.repeatedNoMultiBody,
        action: showSingle,
      );
    }
    if (!vm.showSingleCompany && single > 0) {
      return _FilteredEmpty(
        title: l10n.repeatedFilteredNoMultiTitle(type.label(l10n)),
        body: l10n.repeatedFilteredNoMultiBody(type.label(l10n), single),
        actions: [
          showSingle,
          TextButton(
            onPressed: () => _selectFilter(null),
            child: Text(l10n.showAll),
          ),
        ],
      );
    }
    return _FilteredEmpty(
      title: l10n.repeatedEmptyFilteredTitle(type.label(l10n)),
      body: switch (type) {
        QuestionType.personality => l10n.repeatedEmptyPersonalityBody,
        QuestionType.job => l10n.repeatedEmptyJobBody,
        QuestionType.etc => l10n.repeatedEmptyEtcBody,
      },
      actions: [
        OutlinedButton(
          onPressed: () => _selectFilter(null),
          child: Text(l10n.showAll),
        ),
      ],
    );
  }

  /// Cards, split into sections when the switch is on and both groups
  /// exist (decisions.md #44).
  Widget _cardList(RepeatedQuestionsViewModel vm) {
    final multi = vm.multiCompany;
    final single = vm.singleCompany;
    final sectioned =
        vm.showSingleCompany && multi.isNotEmpty && single.isNotEmpty;
    final entries = <Object>[
      if (sectioned) _Section.multi,
      ...multi,
      if (vm.showSingleCompany) ...[if (sectioned) _Section.single, ...single],
    ];
    return SliverList.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final top = index == 0 ? 0.0 : AppSpacing.md;
        return Padding(
          padding: EdgeInsets.only(top: top),
          child: switch (entry) {
            _Section.multi => _SectionHeader(
              title: AppLocalizations.of(context).sectionMultiCompany,
              count: multi.length,
            ),
            _Section.single => _SectionHeader(
              title: AppLocalizations.of(context).sectionSingleCompany,
              count: single.length,
            ),
            final RepeatedCategory item => RepeatedCategoryCard(
              key: ValueKey(item.categoryId),
              item: item,
              today: vm.today,
              onTap: () => _open(item),
            ),
            _ => const SizedBox.shrink(),
          },
        );
      },
    );
  }
}

enum _Section { multi, single }

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            Text(
              l10n.sectionCount(count),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "회사 1곳만 나온 것도 보기" (decisions.md #43, #46).
class _SingleCompanySwitch extends StatelessWidget {
  const _SingleCompanySwitch({
    required this.value,
    required this.hiddenCount,
    required this.onChanged,
  });

  final bool value;
  final int hiddenCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final showSubtitle = !value && hiddenCount > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        title: Text(
          l10n.showSingleCompanySwitch,
          style: theme.textTheme.bodyLarge,
        ),
        subtitle: showSubtitle
            ? Text(
                l10n.hiddenSingleCompanyCount(hiddenCount),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            : null,
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.filter,
    required this.count,
    required this.showSingleCompany,
  });

  final QuestionType? filter;
  final int count;
  final bool showSingleCompany;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = this.filter;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Text(
        switch ((filter, showSingleCompany)) {
          (null, false) => l10n.repeatedIntroMulti(count),
          (null, true) => l10n.repeatedIntroEverything(count),
          (final type?, false) => l10n.repeatedIntroTypeMulti(
            type.label(l10n),
            count,
          ),
          (final type?, true) => l10n.repeatedIntroType(
            type.label(l10n),
            count,
          ),
        },
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _IntroSkeleton extends StatelessWidget {
  const _IntroSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: SkeletonBar(widthFactor: 0.7),
      ),
    );
  }
}

/// 전체 · 인성 · 직무 · 기타 (single select, fixed enum).
class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final QuestionType? selected;
  final ValueChanged<QuestionType?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = <(QuestionType?, String)>[
      (null, l10n.filterAll),
      for (final type in QuestionType.values) (type, type.shortLabel(l10n)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Semantics(
        container: true,
        label: l10n.typeFilterGroupLabel,
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (type, label) in options)
              FilterChip(
                label: Text(label),
                selected: selected == type,
                onSelected: (_) => onSelected(type),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilteredEmpty extends StatelessWidget {
  const _FilteredEmpty({
    required this.title,
    required this.body,
    required this.actions,
  });

  final String title;
  final String body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: actions,
          ),
        ],
      ),
    );
  }
}

/// One repeated category (handoff 11 item 5).
class RepeatedCategoryCard extends StatelessWidget {
  const RepeatedCategoryCard({
    super.key,
    required this.item,
    required this.today,
    required this.onTap,
  });

  final RepeatedCategory item;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final average = item.averageRating;
    final typeLabel = item.questionType.label(l10n);
    final singleQuestion = item.questionCount == 1;
    final semantics = singleQuestion
        ? l10n.repeatedCardSemanticsSingle
        : l10n.repeatedCardSemantics;
    return TappableCard(
      semanticsLabel: semantics(
        typeLabel,
        item.categoryName,
        item.companyCount,
        item.questionCount,
        average.display,
        ratingLabel(l10n, average.rounded),
        formatRecentDateForSemantics(item.lastAskedAt, today),
      ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(typeLabel, style: secondary),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.categoryName,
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
              RepeatBadge(companyCount: item.companyCount),
              Text(
                l10n.questionCountRecent(
                  item.questionCount,
                  formatRecentDate(item.lastAskedAt, today),
                ),
                style: secondary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                singleQuestion
                    ? l10n.singleRatingLabel
                    : l10n.averageRatingLabel,
                style: secondary,
              ),
              RatingBadge.average(average: average),
            ],
          ),
        ],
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
        SkeletonBar(widthFactor: 0.25, height: 12),
        SizedBox(height: AppSpacing.sm),
        SkeletonBar(widthFactor: 0.5, height: 18),
        SizedBox(height: AppSpacing.sm),
        SkeletonBar(widthFactor: 0.6, height: AppSizes.badgeHeight),
        SizedBox(height: AppSpacing.sm),
        SkeletonBar(widthFactor: 0.45, height: AppSizes.badgeHeight),
      ],
    );
  }
}
