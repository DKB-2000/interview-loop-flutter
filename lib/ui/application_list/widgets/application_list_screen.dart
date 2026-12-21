import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/application.dart';
import '../../../domain/models/application_query.dart';
import '../../../l10n/app_localizations.dart';
import '../../application_detail/view_models/application_detail_view_model.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/choice_sheet.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_message.dart';
import '../view_models/application_list_view_model.dart';
import 'application_card.dart';

/// Distance from the end of the list at which the next page is requested
/// (about three cards, handoff 04 "load next when within 3 items").
const _loadMoreExtent = 360.0;

/// Number of skeleton cards in the first-page loading state.
const _skeletonCount = 4;

/// Opens screen 05 and completes with what changed there.
typedef OpenApplication = Future<ApplicationDetailOutcome?> Function(int id);

/// Opens form 06 (create). Completes with `null` when cancelled; otherwise
/// the new application's detail screen (05) was shown and this completes
/// with what happened there.
typedef CreateApplication = Future<ApplicationDetailOutcome?> Function();

/// Screen 04: 지원 내역 목록.
class ApplicationListScreen extends StatefulWidget {
  const ApplicationListScreen({
    super.key,
    required this.viewModel,
    required this.onOpenApplication,
    required this.onCreateApplication,
  });

  final ApplicationListViewModel viewModel;
  final OpenApplication onOpenApplication;
  final CreateApplication onCreateApplication;

  @override
  State<ApplicationListScreen> createState() => _ApplicationListScreenState();
}

class _ApplicationListScreenState extends State<ApplicationListScreen> {
  // Not kept in PageStorage: a new filter must start at the top.
  final _scrollController = ScrollController(keepScrollOffset: false);

  ApplicationListViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_fillViewportIfNeeded);
    _fillViewportIfNeeded();
  }

  @override
  void didUpdateWidget(ApplicationListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_fillViewportIfNeeded);
      widget.viewModel.addListener(_fillViewportIfNeeded);
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_fillViewportIfNeeded);
    _scrollController.dispose();
    super.dispose();
  }

  /// When a page does not fill the screen there is nothing to scroll, so
  /// scroll notifications never ask for the next page. Check after layout.
  void _fillViewportIfNeeded() {
    if (!_canAutoLoadMore) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_canAutoLoadMore || !_scrollController.hasClients) {
        return;
      }
      final position = _scrollController.position;
      if (position.hasContentDimensions &&
          position.extentAfter < _loadMoreExtent) {
        unawaited(_viewModel.loadMore());
      }
    });
  }

  /// After a failed page only the footer's 다시 시도 retries, so a broken
  /// connection does not fire a request on every scroll frame.
  bool get _canAutoLoadMore =>
      _viewModel.status == ListLoadStatus.success &&
      _viewModel.hasNext &&
      !_viewModel.loadingMore &&
      !_viewModel.loadMoreFailed;

  bool _onScroll(ScrollNotification notification) {
    if (_canAutoLoadMore &&
        notification.metrics.axis == Axis.vertical &&
        notification.metrics.extentAfter < _loadMoreExtent) {
      unawaited(_viewModel.loadMore());
    }
    return false;
  }

  Future<void> _open(Application application) async {
    final outcome = await widget.onOpenApplication(application.id);
    await _handleOutcome(outcome);
  }

  Future<void> _create() async {
    final outcome = await widget.onCreateApplication();
    // A new application exists even when its detail screen changed nothing.
    await _handleOutcome(
      outcome == ApplicationDetailOutcome.unchanged
          ? ApplicationDetailOutcome.changed
          : outcome,
    );
  }

  Future<void> _handleOutcome(ApplicationDetailOutcome? outcome) async {
    if (!mounted) return;
    switch (outcome) {
      case ApplicationDetailOutcome.deleted:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).applicationDeleted),
            ),
          );
        await _viewModel.refresh();
      case ApplicationDetailOutcome.changed:
        await _viewModel.refresh();
      case ApplicationDetailOutcome.unchanged || null:
        break;
    }
  }

  Future<void> _pickStage() async {
    final l10n = AppLocalizations.of(context);
    final current = _viewModel.filter.stageType;
    final index = await showChoiceSheet(
      context: context,
      title: l10n.stageFilterSheetTitle,
      options: [
        l10n.stageFilterSheetAll,
        for (final stage in StageType.values) stage.label(l10n),
      ],
      selectedIndex: current == null ? 0 : current.index + 1,
    );
    if (index == null) return;
    await _viewModel.selectStage(
      index == 0 ? null : StageType.values[index - 1],
    );
  }

  Future<void> _pickSort() async {
    final l10n = AppLocalizations.of(context);
    final index = await showChoiceSheet(
      context: context,
      title: l10n.sortSheetTitle,
      options: [for (final sort in ApplicationSort.values) sort.label(l10n)],
      selectedIndex: _viewModel.filter.sort.index,
    );
    if (index == null) return;
    await _viewModel.selectSort(ApplicationSort.values[index]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final status = _viewModel.status;
        final isEmptyWithoutFilter =
            status == ListLoadStatus.success &&
            _viewModel.items.isEmpty &&
            !_viewModel.filter.hasFilter;
        final showFab = status == ListLoadStatus.success;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.applicationListTitle)),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: _create,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addApplication),
                )
              : null,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isEmptyWithoutFilter)
                _FilterArea(
                  filter: _viewModel.filter,
                  onSelectResult: _viewModel.selectResult,
                  onOpenStageSheet: _pickStage,
                  onOpenSortSheet: _pickSort,
                ),
              if (status != ListLoadStatus.failure && !isEmptyWithoutFilter)
                _CountRow(
                  loading: status == ListLoadStatus.loading,
                  totalElements: _viewModel.totalElements,
                  showReset: !_viewModel.filter.isDefault,
                  onReset: _viewModel.resetFilters,
                ),
              Expanded(child: _buildContent(context, l10n)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, AppLocalizations l10n) {
    switch (_viewModel.status) {
      case ListLoadStatus.loading:
        return Semantics(
          label: l10n.listLoadingSemantics,
          child: ExcludeSemantics(
            child: ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenMargin,
              ),
              itemCount: _skeletonCount,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, _) => const ApplicationCardSkeleton(),
            ),
          ),
        );
      case ListLoadStatus.failure:
        final invalidFilter = _viewModel.isInvalidFilter;
        return ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.error_outline,
            tone: StateMessageTone.error,
            title: invalidFilter
                ? l10n.listInvalidFilterTitle
                : l10n.listErrorTitle,
            body: invalidFilter
                ? l10n.listInvalidFilterBody
                : l10n.networkErrorBody,
            action: invalidFilter
                ? FilledButton.icon(
                    onPressed: _viewModel.resetFilters,
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: Text(l10n.resetFilters),
                  )
                : FilledButton.icon(
                    onPressed: _viewModel.load,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
          ),
        );
      case ListLoadStatus.success:
        return RefreshIndicator(
          onRefresh: _viewModel.refresh,
          child: _viewModel.items.isEmpty
              ? _buildEmpty(l10n)
              : NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: _buildList(),
                ),
        );
    }
  }

  Widget _buildEmpty(AppLocalizations l10n) {
    final filter = _viewModel.filter;
    if (!filter.hasFilter) {
      return ScrollableStateMessage(
        child: StateMessage(
          icon: Icons.work_outline,
          title: l10n.listEmptyTitle,
          body: l10n.listEmptyBody,
        ),
      );
    }
    final conditions = [
      if (filter.result case final result?)
        l10n.quotedCondition(result.label(l10n)),
      if (filter.stageType case final stage?)
        l10n.quotedCondition(stage.label(l10n)),
    ].join(' · ');
    return ScrollableStateMessage(
      child: StateMessage(
        icon: Icons.inbox_outlined,
        title: l10n.listEmptyFilteredTitle,
        body: l10n.listEmptyFilteredBody(conditions),
        action: OutlinedButton(
          onPressed: _viewModel.resetFilters,
          child: Text(l10n.resetFilters),
        ),
      ),
    );
  }

  Widget _buildList() {
    final items = _viewModel.items;
    final showFooter =
        _viewModel.loadingMore ||
        _viewModel.loadMoreFailed ||
        _viewModel.hasNext;
    final today = _viewModel.today;
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(
        left: AppSpacing.screenMargin,
        right: AppSpacing.screenMargin,
        bottom: AppSpacing.fabClearance,
      ),
      itemCount: items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        if (index == items.length) {
          return _PagingFooter(
            failed: _viewModel.loadMoreFailed,
            onRetry: _viewModel.loadMore,
          );
        }
        final application = items[index];
        return ApplicationCard(
          key: ValueKey(application.id),
          application: application,
          today: today,
          onTap: () => _open(application),
        );
      },
    );
  }
}

/// Result chips (row A) and the stage / sort dropdown chips (row B).
class _FilterArea extends StatelessWidget {
  const _FilterArea({
    required this.filter,
    required this.onSelectResult,
    required this.onOpenStageSheet,
    required this.onOpenSortSheet,
  });

  final ApplicationFilter filter;
  final ValueChanged<ApplicationResult?> onSelectResult;
  final VoidCallback onOpenStageSheet;
  final VoidCallback onOpenSortSheet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stageLabel = filter.stageType?.label(l10n) ?? l10n.filterAll;
    final sortLabel = filter.sort.label(l10n);
    const results = <ApplicationResult?>[null, ...ApplicationResult.values];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            label: l10n.resultFilterGroupLabel,
            child: _ChipRow(
              children: [
                for (final result in results)
                  FilterChip(
                    label: Text(result?.label(l10n) ?? l10n.filterAll),
                    selected: filter.result == result,
                    onSelected: (_) => onSelectResult(result),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ChipRow(
            children: [
              _DropdownChip(
                label: l10n.stageFilterChip(stageLabel),
                semanticsLabel: l10n.stageFilterSemantics(stageLabel),
                selected: filter.stageType != null,
                onPressed: onOpenStageSheet,
              ),
              _DropdownChip(
                label: sortLabel,
                semanticsLabel: l10n.sortSemantics(sortLabel),
                icon: Icons.sort,
                selected: false,
                onPressed: onOpenSortSheet,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A horizontally scrollable row of chips (survives large text).
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A chip with a trailing drop-down arrow that opens a sheet.
class _DropdownChip extends StatelessWidget {
  const _DropdownChip({
    required this.label,
    required this.semanticsLabel,
    required this.selected,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final String semanticsLabel;
  final bool selected;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: semanticsLabel,
      onTapHint: l10n.changeTapHint,
      onTap: onPressed,
      excludeSemantics: true,
      child: FilterChip(
        avatar: icon == null ? null : Icon(icon, size: AppIconSize.inButton),
        showCheckmark: false,
        selected: selected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label)),
            const Icon(Icons.arrow_drop_down, size: AppIconSize.inButton),
          ],
        ),
        onSelected: (_) => onPressed(),
      ),
    );
  }
}

/// "총 N건" and the 필터 초기화 button.
class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.loading,
    required this.totalElements,
    required this.showReset,
    required this.onReset,
  });

  final bool loading;
  final int totalElements;
  final bool showReset;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.screenMargin,
          right: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: loading
                  ? const ExcludeSemantics(
                      child: SkeletonBar(widthFactor: 0.2, height: 12),
                    )
                  : Text(
                      l10n.totalCount(totalElements),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
            ),
            if (showReset)
              TextButton(onPressed: onReset, child: Text(l10n.resetFilters)),
          ],
        ),
      ),
    );
  }
}

/// Footer while the next page loads, or its error with retry.
class _PagingFooter extends StatelessWidget {
  const _PagingFooter({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.pagerFooterHeight),
      child: Center(
        child: failed
            ? Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                children: [
                  Text(l10n.loadMoreFailed, style: style),
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
                ],
              )
            : Semantics(
                liveRegion: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox.square(
                      dimension: AppIconSize.standard,
                      child: CircularProgressIndicator(),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Flexible(child: Text(l10n.loadingMore, style: style)),
                  ],
                ),
              ),
      ),
    );
  }
}
