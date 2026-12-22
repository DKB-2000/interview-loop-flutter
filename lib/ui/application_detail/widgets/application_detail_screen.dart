import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/models/app_exception.dart';
import '../../../domain/models/application.dart';
import '../../../domain/models/interview.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_outcome.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/info_notice.dart';
import '../../core/widgets/result_badge.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_message.dart';
import '../../interview_detail/view_models/interview_detail_view_model.dart';
import '../view_models/application_detail_view_model.dart';
import 'change_sheets.dart';
import 'interview_section.dart';

/// Items of the 더보기 menu.
enum _MenuAction { delete }

/// Opens form 06 in edit mode.
typedef EditApplication = Future<FormOutcome<Application>?> Function(
  Application application,
);

/// Opens form 08 in create mode (then 07 for the new interview). `null`
/// when cancelled. [existingInterviews] is `null` when the list is not
/// loaded (08 then leaves the round empty instead of guessing).
typedef CreateInterview = Future<InterviewDetailOutcome?> Function({
  required List<Interview>? existingInterviews,
});

/// Opens screen 07 for [interview].
typedef OpenInterview = Future<InterviewDetailOutcome?> Function(
  Interview interview,
);

/// Screen 05: 지원 내역 상세. Pops with an [ApplicationDetailOutcome] so the
/// list knows whether to refresh.
class ApplicationDetailScreen extends StatelessWidget {
  const ApplicationDetailScreen({
    super.key,
    required this.viewModel,
    required this.onEditApplication,
    required this.onCreateInterview,
    required this.onOpenInterview,
  });

  final ApplicationDetailViewModel viewModel;
  final EditApplication onEditApplication;
  final CreateInterview onCreateInterview;
  final OpenInterview onOpenInterview;

  void _close(BuildContext context) =>
      Navigator.of(context).pop(viewModel.outcome);

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editApplication(
    BuildContext context,
    Application application,
  ) async {
    final outcome = await onEditApplication(application);
    if (!context.mounted) return;
    switch (outcome) {
      case FormSaved(:final value):
        viewModel.applyEditedApplication(value);
        _showSnackBar(context, AppLocalizations.of(context).savedSnack);
      case FormTargetMissing():
        // Deleted elsewhere: reloading shows the 404 state.
        await viewModel.loadAll();
      case FormDeleted() || null:
        break;
    }
  }

  Future<void> _createInterview(BuildContext context) async {
    final outcome = await onCreateInterview(
      existingInterviews: viewModel.interviewsLoaded
          ? viewModel.interviews.toList()
          : null,
    );
    if (!context.mounted || outcome == null) return;
    await _afterInterview(context, outcome);
  }

  Future<void> _openInterview(BuildContext context, Interview interview) async {
    final outcome = await onOpenInterview(interview);
    if (!context.mounted || outcome == null) return;
    await _afterInterview(context, outcome);
  }

  /// Refreshes after 07 closed (it also covers a deleted application: the
  /// reload shows the 404 state).
  Future<void> _afterInterview(
    BuildContext context,
    InterviewDetailOutcome outcome,
  ) async {
    if (outcome == InterviewDetailOutcome.unchanged) return;
    await viewModel.loadAll();
    if (!context.mounted || viewModel.isNotFound) return;
    if (outcome == InterviewDetailOutcome.deleted) {
      _showSnackBar(context, AppLocalizations.of(context).interviewDeleted);
    }
  }

  Future<void> _openJobPosting(BuildContext context, Uri uri) async {
    final failed = AppLocalizations.of(context).openLinkFailed;
    bool opened;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (!opened && context.mounted) _showSnackBar(context, failed);
  }

  Future<void> _changeResult(
    BuildContext context,
    Application application,
  ) async {
    final result = await showResultChangeSheet(
      context: context,
      application: application,
      command: viewModel.changeResult,
    );
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    if (viewModel.application case final updated? when result is Ok) {
      _showSnackBar(context, l10n.resultChanged(updated.result.label(l10n)));
    }
  }

  Future<void> _changeStage(
    BuildContext context,
    Application application,
  ) async {
    final result = await showStageChangeSheet(
      context: context,
      application: application,
      command: viewModel.changeStage,
    );
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case Ok():
        if (viewModel.application case final updated?) {
          _showSnackBar(
            context,
            l10n.stageChanged(updated.stageType.label(l10n)),
          );
        }
      case Error(error: ConflictException()):
        _showSnackBar(context, l10n.stageConflict);
      case Error() || null:
        // 404 switches the screen to its not-found state; cancel does nothing.
        break;
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Application application,
  ) async {
    final l10n = AppLocalizations.of(context);
    final count = viewModel.interviewsLoaded ? viewModel.interviews.length : 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final error = Theme.of(context).colorScheme.error;
        return AlertDialog(
          title: Text(l10n.deleteDialogTitle),
          content: Text(
            count == 0
                ? l10n.deleteDialogBodyNoInterviews(application.companyName)
                : l10n.deleteDialogBody(application.companyName, count),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: error),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;

    await viewModel.delete.execute();
    if (!context.mounted) return;
    switch (viewModel.delete.result) {
      case Ok():
        Navigator.of(context).pop(ApplicationDetailOutcome.deleted);
      case Error(error: NotFoundException()) || null:
        break;
      case Error():
        _showSnackBar(context, l10n.deleteFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        viewModel,
        viewModel.load,
        viewModel.loadInterviews,
      ]),
      builder: (context, _) => PopScope<ApplicationDetailOutcome>(
        // Let the plain back gesture through when nothing changed; otherwise
        // pop with the outcome so the list refreshes.
        canPop: viewModel.outcome == ApplicationDetailOutcome.unchanged,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _close(context);
        },
        child: _buildScaffold(context),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final application = viewModel.application;

    if (viewModel.isNotFound) {
      return Scaffold(
        appBar: AppBar(),
        body: ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.error_outline,
            tone: StateMessageTone.error,
            title: l10n.detailNotFoundTitle,
            body: l10n.detailNotFoundBody,
            action: FilledButton(
              onPressed: () => _close(context),
              child: Text(l10n.backToList),
            ),
          ),
        ),
      );
    }

    if (application == null && viewModel.load.error) {
      return Scaffold(
        appBar: AppBar(),
        body: ScrollableStateMessage(
          child: StateMessage(
            icon: Icons.error_outline,
            tone: StateMessageTone.error,
            title: l10n.detailErrorTitle,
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
        actions: application == null
            ? null
            : [
                IconButton(
                  onPressed: () => _editApplication(context, application),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.editApplication,
                ),
                PopupMenuButton<_MenuAction>(
                  icon: const Icon(Icons.more_vert),
                  tooltip: l10n.moreActions,
                  onSelected: (_) => _confirmDelete(context, application),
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
      floatingActionButton: application == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _createInterview(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addInterview),
            ),
      body: RefreshIndicator(
        onRefresh: viewModel.loadAll,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: application == null
                  ? const _DetailSkeleton()
                  : _ApplicationInfo(
                      application: application,
                      today: viewModel.today,
                      onOpenJobPosting: (uri) => _openJobPosting(context, uri),
                      onChangeResult: () => _changeResult(context, application),
                      onChangeStage: () => _changeStage(context, application),
                    ),
            ),
            InterviewSection(
              interviews: viewModel.interviews,
              loaded: viewModel.interviewsLoaded,
              loading: viewModel.loadInterviews.running,
              failed: viewModel.loadInterviews.error,
              onRetry: viewModel.loadInterviews.execute,
              onOpenInterview: (interview) =>
                  _openInterview(context, interview),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.fabClearance),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header, status card and info rows (handoff 05 layout items 2–4).
class _ApplicationInfo extends StatelessWidget {
  const _ApplicationInfo({
    required this.application,
    required this.today,
    required this.onOpenJobPosting,
    required this.onChangeResult,
    required this.onChangeStage,
  });

  final Application application;
  final DateTime today;
  final ValueChanged<Uri> onOpenJobPosting;
  final VoidCallback onChangeResult;
  final VoidCallback onChangeStage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final jobPostingUri = application.jobPostingUri;
    final appliedAt = application.appliedAt;
    final deadline = application.deadline;
    final days = application.deadlineDaysLeft(today);
    final memo = application.memo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  application.companyName,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                application.position,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      application.source.label(l10n),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (jobPostingUri != null)
                    TextButton.icon(
                      onPressed: () => onOpenJobPosting(jobPostingUri),
                      icon: const Icon(Icons.open_in_new),
                      label: Text(l10n.viewJobPosting),
                    )
                  else
                    const SizedBox(height: AppSizes.minTouchTarget),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: _StatusCard(
            application: application,
            onChangeResult: onChangeResult,
            onChangeStage: onChangeStage,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (appliedAt != null)
          _InfoRow(label: l10n.appliedAtLabel, value: formatDate(appliedAt)),
        if (deadline != null)
          _InfoRow(
            label: l10n.deadlineLabel,
            value: switch (days) {
              null => formatDate(deadline),
              0 => l10n.deadlineWithToday(formatDate(deadline)),
              final d => l10n.deadlineWithDays(formatDate(deadline), d),
            },
          ),
        if (memo != null) _InfoRow(label: l10n.memoLabel, value: memo),
      ],
    );
  }
}

/// Result and stage with their change buttons, plus the final-result summary
/// and the stage lock notice.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.application,
    required this.onChangeResult,
    required this.onChangeStage,
  });

  final Application application;
  final VoidCallback onChangeResult;
  final VoidCallback onChangeStage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locked = application.isStageLocked;
    final stageName = application.stageName;
    final stageLabel = application.stageType.label(l10n);

    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (application.result.isFinal)
            Container(
              color: scheme.surfaceContainerLow,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.md,
                horizontal: AppSpacing.lg,
              ),
              child: Text(
                l10n.finalSummary(stageLabel, application.result.label(l10n)),
                style: theme.textTheme.titleSmall,
              ),
            ),
          _StatusRow(
            label: l10n.resultLabel,
            value: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ResultBadge(result: application.result),
            ),
            action: TextButton(
              onPressed: onChangeResult,
              child: Text(l10n.changeResult),
            ),
          ),
          const Divider(height: 1),
          _StatusRow(
            label: l10n.stageLabel,
            value: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stageLabel, style: theme.textTheme.titleMedium),
                if (stageName != null)
                  Text(
                    stageName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            action: TextButton(
              onPressed: locked ? null : onChangeStage,
              child: Text(l10n.changeStage),
            ),
          ),
          if (locked)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: InfoNotice(
                icon: Icons.lock_outline,
                text: l10n.stageLockedNotice,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.action,
  });

  final String label;
  final Widget value;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.statusRowMinHeight),
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.md,
          bottom: AppSpacing.md,
          left: AppSpacing.lg,
          right: AppSpacing.sm,
        ),
        child: Row(
          children: [
            // Min width instead of a fixed one so the label grows with text.
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSizes.statusLabelColumn,
              ),
              child: Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: value),
            action,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.lg,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSizes.infoKeyColumn,
              ),
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                value,
                style: theme.textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading placeholder for the header and status card.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: l10n.detailLoadingSemantics,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBar(widthFactor: 0.5, height: 24),
              const SizedBox(height: AppSpacing.sm),
              const SkeletonBar(widthFactor: 0.7),
              const SizedBox(height: AppSpacing.sm),
              const SkeletonBar(widthFactor: 0.3),
              const SizedBox(height: AppSpacing.xl),
              Container(
                height: AppSizes.statusRowMinHeight * 2,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SkeletonBar(widthFactor: 0.6),
                    SkeletonBar(widthFactor: 0.6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
