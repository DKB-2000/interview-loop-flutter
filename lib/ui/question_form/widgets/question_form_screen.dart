import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/category.dart';
import '../../../domain/models/interview_context.dart';
import '../../../domain/models/question.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_outcome.dart';
import '../../core/forms/form_view_model.dart';
import '../../core/forms/form_widgets.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../view_models/question_form_view_model.dart';
import 'add_category_dialog.dart';

/// Text scale above which the 대분류 segments use short labels.
const _shortSegmentScale = 1.3;

/// Screen 10: 질문 추가 / 수정 (full-screen dialog). Pops with a
/// [FormOutcome]: saved, or target missing (the interview / question was
/// deleted). Cancel pops with `null`.
class QuestionFormScreen extends StatefulWidget {
  const QuestionFormScreen({
    super.key,
    required this.viewModel,
    required this.interviewContext,
    this.focusAnswer = false,
  });

  final QuestionFormViewModel viewModel;

  /// For the context line under the app bar.
  final InterviewContext interviewContext;

  /// Opened from "답변 쓰기": focus the answer field.
  final bool focusAnswer;

  @override
  State<QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends State<QuestionFormScreen> {
  QuestionFormViewModel get _viewModel => widget.viewModel;

  late final _contentController = TextEditingController(
    text: _viewModel.content,
  );
  late final _answerController = TextEditingController(text: _viewModel.answer);
  final _contentFocus = FocusNode();
  final _answerFocus = FocusNode();
  final _keys = {for (final field in QuestionField.values) field: GlobalKey()};

  @override
  void initState() {
    super.initState();
    if (widget.focusAnswer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _answerFocus.requestFocus();
        _reveal(QuestionField.answer);
      });
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _answerController.dispose();
    _contentFocus.dispose();
    _answerFocus.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    await _viewModel.save.execute();
    if (!mounted) return;
    switch (_viewModel.save.result) {
      case Ok(:final value):
        Navigator.of(context).pop(FormSaved<Question>(value));
      case Error() when _viewModel.submitError == FormSubmitError.notFound:
        await _handleNotFound();
      case Error() when _viewModel.submitError == FormSubmitError.failed:
        final unmapped = _viewModel.unmappedServerMessages;
        if (unmapped.isNotEmpty) {
          _showSnackBar(unmapped.first);
        } else {
          _showSnackBar(
            l10n.saveFailed,
            action: SnackBarAction(label: l10n.retry, onPressed: _save),
          );
        }
      case Error():
        _showSnackBar(l10n.invalidFieldsSnack(_viewModel.issueCount));
        _revealFirstIssue();
      case null:
        break;
    }
  }

  Future<void> _handleNotFound() async {
    final l10n = AppLocalizations.of(context);
    final cause = await _viewModel.explainNotFound();
    if (!mounted) return;
    switch (cause) {
      case NotFoundCause.category:
        _showSnackBar(l10n.categoryGone);
        _reveal(QuestionField.category);
      case NotFoundCause.target:
        _showSnackBar(
          _viewModel.isEdit ? l10n.questionGone : l10n.interviewGone,
        );
        Navigator.of(context).pop(const FormTargetMissing<Question>());
      case NotFoundCause.unknown:
        _showSnackBar(
          l10n.saveFailed,
          action: SnackBarAction(label: l10n.retry, onPressed: _save),
        );
    }
  }

  void _revealFirstIssue() {
    final field = _viewModel.firstFieldWithIssue;
    switch (field) {
      case QuestionField.content:
        _contentFocus.requestFocus();
      case QuestionField.answer:
        _answerFocus.requestFocus();
      case final field?:
        _reveal(field);
      case null:
        break;
    }
  }

  void _reveal(QuestionField field) {
    if (_keys[field]?.currentContext case final context?) {
      Scrollable.ensureVisible(
        context,
        alignment: 0.2,
        duration: const Duration(milliseconds: 200),
      );
    }
  }

  Future<void> _addCategory(QuestionType type) async {
    final l10n = AppLocalizations.of(context);
    final view = View.of(context);
    final direction = Directionality.of(context);
    final result = await showAddCategoryDialog(
      context: context,
      viewModel: _viewModel,
      type: type,
    );
    if (result case NewCategorySelected(:final category)) {
      SemanticsService.sendAnnouncement(
        view,
        l10n.categoryAddedAnnouncement(category.name),
        direction,
      ).ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ctx = widget.interviewContext;
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        _viewModel.save,
        _viewModel.loadCategories,
        _viewModel.addCategory,
      ]),
      builder: (context, _) {
        final vm = _viewModel;
        final busy = vm.busy;
        String? issue(
          QuestionField field, {
          String? requiredText,
          String? tooLongText,
          String? missingText,
        }) => fieldIssueText(
          l10n,
          vm.issueFor(field),
          requiredText: requiredText,
          tooLongText: tooLongText,
          missingText: missingText,
        );

        return FormScaffold(
          title: vm.isEdit ? l10n.editQuestion : l10n.addQuestion,
          busy: busy,
          saving: vm.saving,
          canSave: vm.canSave,
          needsDiscardConfirmation: vm.needsDiscardConfirmation,
          onSave: _save,
          fieldSpacing: AppSpacing.xl,
          discardCopy: (
            title: vm.isEdit
                ? l10n.questionDiscardEditTitle
                : l10n.questionDiscardCreateTitle,
            body: l10n.questionDiscardBody,
            keep: vm.isEdit ? l10n.keepModifying : l10n.keepEditing,
            discard: l10n.discard,
          ),
          header: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              joinWithDots([
                ctx.companyName,
                l10n.roundTitle(ctx.round),
                ctx.format?.label(l10n),
                formatDateWithWeekday(ctx.interviewedAt, locale),
              ]),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          children: [
            TextField(
              key: _keys[QuestionField.content],
              controller: _contentController,
              focusNode: _contentFocus,
              enabled: !busy,
              autofocus: !vm.isEdit,
              minLines: 1,
              maxLines: 4,
              maxLength: QuestionLimits.contentMax,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              buildCounter: _counter,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.next,
              onChanged: (v) => vm.content = v,
              decoration: InputDecoration(
                labelText: l10n.questionFieldLabel,
                hintText: l10n.questionFieldHint,
                errorText: issue(
                  QuestionField.content,
                  requiredText: l10n.questionContentRequired,
                  tooLongText: l10n.questionContentTooLong,
                ),
                errorMaxLines: 3,
              ),
            ),
            _CategoryPicker(
              key: _keys[QuestionField.category],
              viewModel: vm,
              enabled: !busy,
              errorText: issue(
                QuestionField.category,
                requiredText: l10n.categoryRequired,
                missingText: l10n.categoryGone,
              ),
              onAddCategory: _addCategory,
            ),
            TextField(
              key: _keys[QuestionField.answer],
              controller: _answerController,
              focusNode: _answerFocus,
              enabled: !busy,
              minLines: 5,
              maxLines: 12,
              maxLength: QuestionLimits.answerMax,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              buildCounter: _counter,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              onChanged: (v) => vm.answer = v,
              decoration: InputDecoration(
                labelText: l10n.answerFieldLabel,
                hintText: l10n.answerFieldHint,
                helperText: l10n.answerFieldHelper,
                helperMaxLines: 3,
                alignLabelWithHint: true,
                errorText: issue(
                  QuestionField.answer,
                  tooLongText: l10n.answerTooLong,
                ),
                errorMaxLines: 3,
              ),
            ),
            _RatingPicker(
              key: _keys[QuestionField.rating],
              rating: vm.rating,
              enabled: !busy,
              errorText: issue(
                QuestionField.rating,
                requiredText: l10n.ratingRequired,
              ),
              onChanged: (rating) => vm.rating = rating,
            ),
          ],
        );
      },
    );
  }

  Widget _counter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) {
    final l10n = AppLocalizations.of(context);
    final max = maxLength ?? 0;
    final theme = Theme.of(context);
    return Semantics(
      label: l10n.charCounterSemantics(currentLength, max),
      excludeSemantics: true,
      child: Text(
        l10n.charCounter(currentLength, max),
        style: theme.textTheme.bodySmall?.copyWith(
          color: currentLength > max
              ? theme.colorScheme.error
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// A required group: "{label}" header (error-colored when invalid) with the
/// current choice on the right, the control, and an error line.
class _FieldGroup extends StatelessWidget {
  const _FieldGroup({
    required this.label,
    required this.summary,
    required this.summarySelected,
    required this.child,
    this.errorText,
  });

  final String label;
  final String summary;
  final bool summarySelected;
  final Widget child;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final errorText = this.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          hint: l10n.requiredHint,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: errorText == null ? null : scheme.error,
                ),
              ),
              Text(
                summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: summarySelected
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
        if (errorText != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              top: AppSpacing.xs,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            ),
          ),
      ],
    );
  }
}

/// 대분류 segments → 소분류 chips (built-in, then "직접 추가한 카테고리",
/// then "카테고리 추가"), with loading and error states (decisions.md #27).
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    super.key,
    required this.viewModel,
    required this.enabled,
    required this.errorText,
    required this.onAddCategory,
  });

  final QuestionFormViewModel viewModel;
  final bool enabled;
  final String? errorText;
  final ValueChanged<QuestionType> onAddCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = viewModel.type;
    final name = viewModel.selectedCategoryName;
    final short =
        MediaQuery.textScalerOf(context).scale(1) > _shortSegmentScale;
    return _FieldGroup(
      label: l10n.categoryFieldLabel,
      summary: type != null && name != null
          ? categoryPath(l10n, type, name)
          : l10n.notSelected,
      summarySelected: type != null && name != null,
      errorText: errorText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: l10n.majorTypeGroupLabel,
            container: true,
            child: SegmentedButton<QuestionType>(
              expandedInsets: EdgeInsets.zero,
              emptySelectionAllowed: true,
              selected: {?type},
              onSelectionChanged: enabled
                  ? (selection) {
                      if (selection.isNotEmpty) {
                        viewModel.selectType(selection.first);
                      }
                    }
                  : null,
              segments: [
                for (final t in QuestionType.values)
                  ButtonSegment(
                    value: t,
                    label: Text(
                      short ? t.shortLabel(l10n) : t.label(l10n),
                      semanticsLabel: t.label(l10n),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (type == null)
            const _TypeHint()
          else
            _categoryChips(context, type),
        ],
      ),
    );
  }

  Widget _categoryChips(BuildContext context, QuestionType type) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (!viewModel.categoriesLoaded) {
      if (viewModel.loadCategories.error && !viewModel.loadCategories.running) {
        return _CategoriesError(onRetry: viewModel.loadCategories.execute);
      }
      return const _ChipSkeletons();
    }
    final groups = viewModel.categoriesOf(type);
    Widget chip(Category category) => ChoiceChip(
      key: ValueKey('category-${category.id}'),
      label: Text(category.name),
      selected: viewModel.categoryId == category.id,
      onSelected: enabled ? (_) => viewModel.selectCategory(category) : null,
    );
    return Semantics(
      container: true,
      label: l10n.categoryGroupSemantics(type.label(l10n)),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final category in groups.builtIn) chip(category),
          if (groups.custom.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.customCategoriesCaption,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          for (final category in groups.custom) chip(category),
          ActionChip(
            avatar: Icon(Icons.add, color: scheme.primary),
            label: Text(
              l10n.addCategory,
              style: TextStyle(color: scheme.primary),
            ),
            onPressed: enabled ? () => onAddCategory(type) : null,
          ),
        ],
      ),
    );
  }
}

class _TypeHint extends StatelessWidget {
  const _TypeHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Text(
        AppLocalizations.of(context).categoryTypeHint,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _CategoriesError extends StatelessWidget {
  const _CategoriesError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        end: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.error_outline,
              size: AppIconSize.inButton,
              color: scheme.error,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.categoriesLoadError,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _ChipSkeletons extends StatelessWidget {
  const _ChipSkeletons();

  static const _widths = [72.0, 88.0, 64.0, 96.0, 80.0];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    return Semantics(
      label: AppLocalizations.of(context).categoriesLoadingSemantics,
      child: ExcludeSemantics(
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final width in _widths)
              Container(
                width: width,
                height: AppSizes.chipSkeletonHeight,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 자기 평가: 1–5 segments with the meaning in the header and the scale
/// captions below.
class _RatingPicker extends StatelessWidget {
  const _RatingPicker({
    super.key,
    required this.rating,
    required this.enabled,
    required this.errorText,
    required this.onChanged,
  });

  final int? rating;
  final bool enabled;
  final String? errorText;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final rating = this.rating;
    return _FieldGroup(
      label: l10n.ratingFieldLabel,
      summary: rating == null
          ? l10n.notSelected
          : l10n.ratingBadge('$rating', ratingLabel(l10n, rating)),
      summarySelected: rating != null,
      errorText: errorText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: l10n.selfRatingLabel,
            container: true,
            child: SegmentedButton<int>(
              expandedInsets: EdgeInsets.zero,
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              selected: {?rating},
              onSelectionChanged: enabled
                  ? (selection) {
                      if (selection.isNotEmpty) onChanged(selection.first);
                    }
                  : null,
              segments: [
                for (
                  var value = QuestionLimits.ratingMin;
                  value <= QuestionLimits.ratingMax;
                  value++
                )
                  ButtonSegment(
                    value: value,
                    label: Text(
                      '$value',
                      semanticsLabel: l10n.ratingSemantics(
                        '$value',
                        ratingLabel(l10n, value),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(l10n.ratingScaleMin, style: caption)),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    l10n.ratingScaleMax,
                    style: caption,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
