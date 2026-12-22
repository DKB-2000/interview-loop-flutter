import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_exception.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/question.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/theme/dimens.dart';
import '../view_models/question_form_view_model.dart';

/// Opens screen 12 for a category (the delete-refused notice's "이 카테고리
/// 질문 보기"). Pushed over the form and the sheet; back returns to the
/// open sheet.
typedef OpenCategoryQuestions = Future<void> Function(Category category);

/// Text scale above which row names wrap to two lines instead of one.
const _wrapNameScale = 1.3;

/// Max sheet height as a fraction of the screen (handoff 10 item 6).
const _maxHeightFactor = 0.9;

/// Shows the "내 카테고리 관리" sheet for the user categories of [type]
/// (handoff 10 frames 10–15, decisions.md #38–42). Every change is saved on
/// the server at once, so closing never asks for confirmation.
Future<void> showManageCategoriesSheet({
  required BuildContext context,
  required QuestionFormViewModel viewModel,
  required QuestionType type,
  required OpenCategoryQuestions onOpenCategoryQuestions,
}) {
  FocusScope.of(context).unfocus();
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: scheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.extraLarge),
      ),
    ),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * _maxHeightFactor,
    ),
    builder: (context) => ManageCategoriesSheet(
      viewModel: viewModel,
      type: type,
      onOpenCategoryQuestions: onOpenCategoryQuestions,
    ),
  );
}

/// The notice shown in the sheet (only one at a time).
sealed class _Notice {
  const _Notice();
}

/// Under the row of [category].
final class _RowNotice extends _Notice {
  const _RowNotice(this.category, this.kind);

  final Category category;
  final _RowNoticeKind kind;
}

enum _RowNoticeKind {
  /// 409 on delete: a question uses it (calm, not an error).
  inUse,

  /// Network / 5xx on delete.
  deleteFailed,

  /// 409 on rename that is not a duplicate.
  cannotChange,
}

/// At the top of the list: the category was deleted elsewhere (404 on
/// rename).
final class _AlreadyDeletedNotice extends _Notice {
  const _AlreadyDeletedNotice();
}

/// Body of the manage sheet. Public for tests.
class ManageCategoriesSheet extends StatefulWidget {
  const ManageCategoriesSheet({
    super.key,
    required this.viewModel,
    required this.type,
    required this.onOpenCategoryQuestions,
  });

  final QuestionFormViewModel viewModel;
  final QuestionType type;
  final OpenCategoryQuestions onOpenCategoryQuestions;

  @override
  State<ManageCategoriesSheet> createState() => _ManageCategoriesSheetState();
}

class _ManageCategoriesSheetState extends State<ManageCategoriesSheet> {
  _Notice? _notice;

  QuestionFormViewModel get _viewModel => widget.viewModel;

  void _announce(String message) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    ).ignore();
  }

  Future<void> _rename(Category category) async {
    setState(() => _notice = null);
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<RenameCategoryOutcome>(
      context: context,
      builder: (context) =>
          _RenameCategoryDialog(viewModel: _viewModel, category: category),
    );
    if (!mounted) return;
    switch (result) {
      case CategoryRenamed(category: final renamed):
        _announce(l10n.categoryRenamedAnnouncement(renamed.name));
      case RenameRefused():
        setState(
          () => _notice = _RowNotice(category, _RowNoticeKind.cannotChange),
        );
      case RenameTargetGone():
        setState(() => _notice = const _AlreadyDeletedNotice());
        _announce(l10n.categoryAlreadyDeleted);
      case RenameDuplicate() || null:
        break;
    }
  }

  Future<void> _confirmDelete(Category category) async {
    setState(() => _notice = null);
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteCategoryTitle(category.name)),
        content: Text(l10n.deleteCategoryBody),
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
    if (confirmed ?? false) await _delete(category);
  }

  /// Runs DELETE (also the "다시 시도" of a failed delete, without asking
  /// again).
  Future<void> _delete(Category category) async {
    if (!mounted) return;
    setState(() => _notice = null);
    final l10n = AppLocalizations.of(context);
    final result = await _viewModel.deleteCategory(category);
    if (!mounted) return;
    switch (result) {
      case Ok(value: CategoryDeleted(:final selectionCleared)):
        _announce(
          selectionCleared
              ? l10n.categoryDeletedSelectionClearedAnnouncement(category.name)
              : l10n.categoryDeletedAnnouncement(category.name),
        );
      case Ok(value: CategoryAlreadyGone()):
        _announce(l10n.categoryAlreadyDeleted);
      case Ok(value: CategoryInUse()):
        setState(() => _notice = _RowNotice(category, _RowNoticeKind.inUse));
      case Error():
        setState(
          () => _notice = _RowNotice(category, _RowNoticeKind.deleteFailed),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final groups = _viewModel.categoriesOf(widget.type);
        final custom = groups.custom;
        final notice = _notice;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.xl,
                end: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.manageSheetTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.close),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Text(
                l10n.manageSheetSubtitle(
                  widget.type.label(l10n),
                  custom.length,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: AppSpacing.md,
                  bottom: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (notice is _AlreadyDeletedNotice)
                      _NoticeBox(
                        icon: Icons.info_outline,
                        title: l10n.categoryAlreadyDeleted,
                      ),
                    if (custom.isEmpty)
                      const _EmptyState()
                    else ...[
                      const Divider(height: 1),
                      for (final category in custom) ...[
                        _CategoryRow(
                          category: category,
                          selected: _viewModel.categoryId == category.id,
                          busy: _viewModel.isCategoryBusy(category.id),
                          onRename: () => _rename(category),
                          onDelete: () => _confirmDelete(category),
                        ),
                        if (notice
                            case _RowNotice(
                              category: final noticed,
                              :final kind,
                            )
                            when noticed.id == category.id)
                          _rowNotice(context, category, kind),
                        const Divider(height: 1),
                      ],
                    ],
                    _LockNote(builtIn: groups.builtIn),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _rowNotice(
    BuildContext context,
    Category category,
    _RowNoticeKind kind,
  ) {
    final l10n = AppLocalizations.of(context);
    return switch (kind) {
      _RowNoticeKind.inUse => _NoticeBox(
        icon: Icons.info_outline,
        title: l10n.categoryInUseTitle,
        body: l10n.categoryInUseBody,
        action: TextButton.icon(
          onPressed: () => widget.onOpenCategoryQuestions(category),
          icon: const Icon(Icons.category_outlined),
          label: Text(l10n.viewCategoryQuestions),
        ),
      ),
      _RowNoticeKind.deleteFailed => _NoticeBox(
        icon: Icons.error_outline,
        isError: true,
        title: l10n.deleteFailed,
        body: l10n.networkErrorBody,
        action: TextButton.icon(
          onPressed: () => _delete(category),
          icon: const Icon(Icons.refresh),
          label: Text(l10n.retry),
        ),
      ),
      _RowNoticeKind.cannotChange => _NoticeBox(
        icon: Icons.info_outline,
        title: l10n.categoryCannotChange,
      ),
    };
  }
}

/// One user category with visible rename and delete buttons (no hidden
/// gestures, decisions.md #39). The row itself is not tappable.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.selected,
    required this.busy,
    required this.onRename,
    required this.onDelete,
  });

  final Category category;
  final bool selected;
  final bool busy;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final wrap = MediaQuery.textScalerOf(context).scale(1) > _wrapNameScale;
    final Widget trailing;
    if (busy) {
      trailing = SizedBox.square(
        dimension: AppSizes.minTouchTarget,
        child: Center(
          child: Semantics(
            label: l10n.saving,
            child: const SizedBox.square(
              dimension: AppIconSize.standard,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    } else {
      // Short tooltips, names in the semantics labels (handoff 10 a11y).
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: l10n.renameCategory,
            excludeFromSemantics: true,
            child: IconButton(
              onPressed: onRename,
              color: scheme.onSurfaceVariant,
              icon: Icon(
                Icons.edit_outlined,
                semanticLabel: l10n.renameCategorySemantics(category.name),
              ),
            ),
          ),
          Tooltip(
            message: l10n.delete,
            excludeFromSemantics: true,
            child: IconButton(
              onPressed: onDelete,
              color: scheme.onSurfaceVariant,
              icon: Icon(
                Icons.delete_outline,
                semanticLabel: l10n.deleteCategorySemantics(category.name),
              ),
            ),
          ),
        ],
      );
    }
    return ListTile(
      key: ValueKey('manage-category-${category.id}'),
      minTileHeight: AppSizes.manageRowMinHeight,
      contentPadding: const EdgeInsetsDirectional.only(
        start: AppSpacing.xl,
        end: AppSpacing.xs,
      ),
      title: Text(
        category.name,
        style: theme.textTheme.bodyLarge,
        maxLines: wrap ? 2 : 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: selected
          ? Text(
              l10n.currentlySelectedCategory,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          : null,
      trailing: trailing,
    );
  }
}

/// Calm notice under a row (or at the top): `surfaceContainerHighest` box,
/// icon, title, optional body and action. A live region.
class _NoticeBox extends StatelessWidget {
  const _NoticeBox({
    required this.icon,
    required this.title,
    this.body,
    this.action,
    this.isError = false,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  /// Only the icon turns `error`; the box and text stay neutral.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = this.body;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        margin: const EdgeInsetsDirectional.only(
          start: AppSpacing.xl,
          end: AppSpacing.lg,
          bottom: AppSpacing.md,
          top: AppSpacing.xs,
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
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
                color: isError ? scheme.error : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (body != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (action case final action?)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: action,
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

/// "기본 카테고리({first two} 등 {k}개)는 이름을 바꾸거나 삭제할 수 없어요."
class _LockNote extends StatelessWidget {
  const _LockNote({required this.builtIn});

  final List<Category> builtIn;

  @override
  Widget build(BuildContext context) {
    if (builtIn.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final names = builtIn.take(2).map((c) => c.name).join(', ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.lock_outline,
              size: AppIconSize.inBadge,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.builtInLockNote(names, builtIn.length),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.manageEmptyTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.manageEmptyBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// "이름 바꾸기" (handoff 10 frames 11–12). Pops with the outcome, or
/// `null` when cancelled. Field errors stay in the dialog.
class _RenameCategoryDialog extends StatefulWidget {
  const _RenameCategoryDialog({
    required this.viewModel,
    required this.category,
  });

  final QuestionFormViewModel viewModel;
  final Category category;

  @override
  State<_RenameCategoryDialog> createState() => _RenameCategoryDialogState();
}

class _RenameCategoryDialogState extends State<_RenameCategoryDialog> {
  late final _controller = TextEditingController(text: widget.category.name)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.category.name.length,
    );

  bool _saving = false;

  /// Name the server reported as a duplicate (until the text changes).
  String? _serverDuplicate;

  /// Server 400 message or request failure text (until the text changes).
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {
    if (_controller.text.trim() != _serverDuplicate) _serverDuplicate = null;
    _error = null;
  });

  String get _name => _controller.text.trim();

  bool get _tooLong => _name.length > CategoryLimits.nameMax;

  bool get _duplicate =>
      _serverDuplicate == _name ||
      widget.viewModel.findDuplicate(
            widget.category.type,
            _name,
            excludeId: widget.category.id,
          ) !=
          null;

  bool get _canSave =>
      !_saving &&
      _name.isNotEmpty &&
      !_tooLong &&
      _name != widget.category.name.trim() &&
      !_duplicate;

  Future<void> _save() async {
    if (!_canSave) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final name = _name;
    final result = await widget.viewModel.renameCategory(widget.category, name);
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case Ok(value: RenameDuplicate()):
        setState(() => _serverDuplicate = name);
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Error(error: ValidationException(:final fieldErrors)):
        setState(() => _error = fieldErrors['name'] ?? l10n.saveFailedInline);
      case Error():
        setState(() => _error = l10n.saveFailedInline);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final String? errorText;
    if (_duplicate && _name.isNotEmpty) {
      errorText = l10n.renameCategoryDuplicate(_name);
    } else if (_tooLong) {
      errorText = l10n.categoryNameTooLong;
    } else {
      errorText = _error;
    }
    return AlertDialog(
      backgroundColor: scheme.surfaceContainerHigh,
      title: Text(l10n.renameCategory),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.renameCategoryBody(widget.category.name),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _controller,
              autofocus: true,
              enabled: !_saving,
              maxLength: CategoryLimits.nameMax,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: l10n.categoryNameLabel,
                helperText: l10n.renameCategoryHelper,
                helperMaxLines: 3,
                errorText: errorText,
                errorMaxLines: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _canSave ? _save : null,
          child: _saving
              ? Semantics(
                  label: l10n.saving,
                  child: const SizedBox.square(
                    dimension: AppIconSize.inButton,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}
