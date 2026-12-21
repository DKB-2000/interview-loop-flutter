import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_exception.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/question.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/theme/dimens.dart';
import '../view_models/question_form_view_model.dart';

/// What the add-category dialog closed with.
sealed class AddCategoryDialogResult {
  const AddCategoryDialogResult();
}

/// A new category was created (and selected by the view model).
final class NewCategorySelected extends AddCategoryDialogResult {
  const NewCategorySelected(this.category);

  final Category category;
}

/// The user chose the existing category with the same name.
final class ExistingCategorySelected extends AddCategoryDialogResult {
  const ExistingCategorySelected(this.category);

  final Category category;
}

/// Shows the "카테고리 추가" dialog for [type] (handoff 10 frames 3–4).
Future<AddCategoryDialogResult?> showAddCategoryDialog({
  required BuildContext context,
  required QuestionFormViewModel viewModel,
  required QuestionType type,
}) {
  return showDialog<AddCategoryDialogResult>(
    context: context,
    builder: (context) => _AddCategoryDialog(viewModel: viewModel, type: type),
  );
}

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog({required this.viewModel, required this.type});

  final QuestionFormViewModel viewModel;
  final QuestionType type;

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _controller = TextEditingController();

  /// Shown when the name exists ("‘{name}’ 카테고리가 이미 있어요.").
  String? _duplicateName;
  Category? _existing;

  /// Other field error (server 400 or request failure).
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

  void _onChanged() {
    if (_duplicateName != null || _error != null) {
      setState(() {
        _duplicateName = null;
        _existing = null;
        _error = null;
      });
    } else {
      setState(() {});
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final command = widget.viewModel.addCategory;
    await command.execute(_controller.text);
    if (!mounted) return;
    switch (command.result) {
      case Ok(value: CategoryAdded(:final category)):
        Navigator.of(context).pop(NewCategorySelected(category));
      case Ok(value: CategoryDuplicate(:final existing)):
        setState(() {
          _duplicateName = _controller.text.trim();
          _existing = existing;
        });
      case Error(error: ValidationException(:final fieldErrors)):
        setState(() => _error = fieldErrors['name'] ?? l10n.addCategoryFailed);
      case Error() || null:
        setState(() => _error = l10n.addCategoryFailed);
    }
  }

  void _selectExisting(Category existing) {
    widget.viewModel.selectCategory(existing);
    Navigator.of(context).pop(ExistingCategorySelected(existing));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: widget.viewModel.addCategory,
      builder: (context, _) {
        final running = widget.viewModel.addCategory.running;
        final existing = _existing;
        final duplicateName = _duplicateName;
        final empty = _controller.text.trim().isEmpty;
        final Widget confirm;
        if (existing != null) {
          confirm = TextButton(
            onPressed: () => _selectExisting(existing),
            child: Text(l10n.selectExistingCategory),
          );
        } else {
          confirm = TextButton(
            onPressed: empty || running || duplicateName != null
                ? null
                : _submit,
            child: running
                ? Semantics(
                    label: l10n.saving,
                    child: const SizedBox.square(
                      dimension: AppIconSize.inButton,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Text(l10n.add),
          );
        }
        return AlertDialog(
          backgroundColor: scheme.surfaceContainerHigh,
          title: Text(l10n.addCategory),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.addCategoryDialogBody(widget.type.label(l10n)),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  enabled: !running,
                  maxLength: CategoryLimits.nameMax,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    if (existing != null) {
                      _selectExisting(existing);
                    } else if (!empty && duplicateName == null) {
                      _submit();
                    }
                  },
                  decoration: InputDecoration(
                    labelText: l10n.categoryNameLabel,
                    helperText: l10n.categoryNameHelper,
                    errorText: duplicateName != null
                        ? l10n.categoryDuplicate(duplicateName)
                        : _error,
                    errorMaxLines: 3,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: running ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            confirm,
          ],
        );
      },
    );
  }
}
