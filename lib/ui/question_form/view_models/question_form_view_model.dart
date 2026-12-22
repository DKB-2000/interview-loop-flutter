import 'dart:collection';

import '../../../data/repositories/category/category_repository.dart';
import '../../../data/repositories/question/question_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/question.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_view_model.dart';

/// Fields of form 10 in display order, with their request body names.
enum QuestionField implements FormFieldKey {
  content('content'),
  category('categoryId'),
  answer('answer'),
  rating('rating');

  const QuestionField(this.apiName);

  @override
  final String? apiName;
}

/// What adding a category led to.
sealed class AddCategoryOutcome {
  const AddCategoryOutcome();
}

/// The category was created and selected.
final class CategoryAdded extends AddCategoryOutcome {
  const CategoryAdded(this.category);

  final Category category;
}

/// The name already exists within the type (client check or 409).
/// [existing] is `null` when the server reported a duplicate the reloaded
/// list does not show (e.g. a stricter server-side comparison).
final class CategoryDuplicate extends AddCategoryOutcome {
  const CategoryDuplicate(this.existing);

  final Category? existing;
}

/// What renaming a category led to (handoff 10 "Rename").
sealed class RenameCategoryOutcome {
  const RenameCategoryOutcome();
}

/// Renamed; the loaded list, chips and summary show the new name.
final class CategoryRenamed extends RenameCategoryOutcome {
  const CategoryRenamed(this.category);

  final Category category;
}

/// 409 and the reloaded list has a same-type category with that name.
final class RenameDuplicate extends RenameCategoryOutcome {
  const RenameDuplicate();
}

/// 409 for another reason (e.g. the category became built-in).
final class RenameRefused extends RenameCategoryOutcome {
  const RenameRefused();
}

/// 404: deleted elsewhere. The list was reloaded.
final class RenameTargetGone extends RenameCategoryOutcome {
  const RenameTargetGone();
}

/// What deleting a category led to (handoff 10 "Delete").
sealed class DeleteCategoryOutcome {
  const DeleteCategoryOutcome({required this.selectionCleared});

  /// Whether the form's selection was this category and got cleared.
  final bool selectionCleared;
}

/// Deleted.
final class CategoryDeleted extends DeleteCategoryOutcome {
  const CategoryDeleted({required super.selectionCleared});
}

/// 404: it was already deleted; removed from the list as if deleted now.
final class CategoryAlreadyGone extends DeleteCategoryOutcome {
  const CategoryAlreadyGone({required super.selectionCleared});
}

/// 409 on a user category: a question uses it (decisions.md #40; the API
/// has no error code, so the reason is inferred from `builtIn == false`).
final class CategoryInUse extends DeleteCategoryOutcome {
  const CategoryInUse() : super(selectionCleared: false);
}

/// How a 404 on save is explained (handoff 10 "404 on save").
enum NotFoundCause {
  /// The selected category was deleted; the selection was cleared.
  category,

  /// The interview (create) or question (edit) was deleted.
  target,

  /// Categories could not be reloaded to tell.
  unknown,
}

/// View model for screen 10 (질문 추가 / 수정).
class QuestionFormViewModel extends FormViewModel<QuestionField, Question> {
  QuestionFormViewModel({
    required this._questionRepository,
    required this._categoryRepository,
    this.interviewId,
    this.initial,
  }) : assert(interviewId != null || initial != null),
       _content = initial?.content ?? '',
       _answer = initial?.answer ?? '',
       _type = initial?.questionType,
       _categoryId = initial?.categoryId,
       _rating = initial?.rating {
    loadCategories = Command0(_loadCategories);
    addCategory = Command1(_addCategory);
  }

  final QuestionRepository _questionRepository;
  final CategoryRepository _categoryRepository;

  /// The interview to add to (create mode).
  final int? interviewId;

  /// The question being edited, or `null` when creating.
  final Question? initial;

  /// `GET /categories` (all types at once).
  late final Command0<void> loadCategories;

  /// `POST /categories` under the selected type, with a client duplicate
  /// check first.
  late final Command1<AddCategoryOutcome, String> addCategory;

  String _content;
  String _answer;
  QuestionType? _type;
  int? _categoryId;
  int? _rating;
  List<Category> _categories = const [];
  bool _categoriesLoaded = false;
  bool _categoryGone = false;
  final Set<int> _busyCategoryIds = {};

  String get content => _content;
  String get answer => _answer;

  /// Selected major type (create mode starts with none).
  QuestionType? get type => _type;
  int? get categoryId => _categoryId;
  int? get rating => _rating;

  bool get categoriesLoaded => _categoriesLoaded;

  @override
  bool get isEdit => initial != null;

  /// Whether a save or a category request runs (fields read-only).
  bool get busy => saving || addCategory.running;

  @override
  bool get canSave => !busy && (!isEdit || isDirty);

  set content(String value) =>
      _set(QuestionField.content, () => _content = value);
  set answer(String value) => _set(QuestionField.answer, () => _answer = value);
  set rating(int? value) => _set(QuestionField.rating, () => _rating = value);

  /// Selects a major type; clears the category when it belongs to another
  /// type (decisions.md #28).
  void selectType(QuestionType type) {
    if (_type == type) return;
    _type = type;
    if (_categoryId != null && _typeOf(_categoryId!) != type) {
      _categoryId = null;
    }
    fieldChanged(QuestionField.category);
  }

  /// Selects a category (and its type).
  void selectCategory(Category category) {
    _type = category.type;
    _categoryId = category.id;
    _categoryGone = false;
    fieldChanged(QuestionField.category);
  }

  /// Categories of [type] in server order, built-in ones first.
  ({List<Category> builtIn, List<Category> custom}) categoriesOf(
    QuestionType type,
  ) {
    final ofType = _categories.where((c) => c.type == type);
    return (
      builtIn: UnmodifiableListView(ofType.where((c) => c.builtIn).toList()),
      custom: UnmodifiableListView(ofType.where((c) => !c.builtIn).toList()),
    );
  }

  /// Name of the selected category (from the list, or from the edited
  /// question before the list loads).
  String? get selectedCategoryName {
    final id = _categoryId;
    if (id == null) return null;
    final found = _categories.where((c) => c.id == id).firstOrNull;
    if (found != null) return found.name;
    final initial = this.initial;
    return initial != null && initial.categoryId == id
        ? initial.categoryName
        : null;
  }

  /// Whether a rename or delete of [categoryId] is in flight (its row in
  /// the manage sheet shows a progress indicator; other rows stay usable).
  bool isCategoryBusy(int categoryId) => _busyCategoryIds.contains(categoryId);

  /// The category of [type] named [name] (trimmed, exact), other than
  /// [excludeId]. Built-in ones count (rename duplicate check).
  Category? findDuplicate(QuestionType type, String name, {int? excludeId}) {
    final wanted = name.trim();
    return _categories
        .where(
          (c) => c.id != excludeId && c.type == type && c.name.trim() == wanted,
        )
        .firstOrNull;
  }

  /// `PUT /categories/{id}`. Saved immediately; does not make the form
  /// dirty (decisions.md #42). Field errors (400) and request failures come
  /// back as `Result.error`.
  Future<Result<RenameCategoryOutcome>> renameCategory(
    Category category,
    String rawName,
  ) async {
    final name = rawName.trim();
    _setBusy(category.id, true);
    final result = await _categoryRepository.renameCategory(category.id, name);
    _setBusy(category.id, false);
    switch (result) {
      case Ok(:final value):
        _categories = [
          for (final c in _categories) c.id == value.id ? value : c,
        ];
        notify();
        return Result.ok(CategoryRenamed(value));
      case Error(error: ConflictException()):
        await _reloadCategories();
        return Result.ok(
          findDuplicate(category.type, name, excludeId: category.id) != null
              ? const RenameDuplicate()
              : const RenameRefused(),
        );
      case Error(error: NotFoundException()):
        await _reloadCategories();
        _clearSelectionIfMissing();
        return const Result.ok(RenameTargetGone());
      case Error(:final error):
        return Result.error(error);
    }
  }

  /// `DELETE /categories/{id}`. Saved immediately; clears the selection
  /// when it was this category. Request failures come back as
  /// `Result.error`.
  Future<Result<DeleteCategoryOutcome>> deleteCategory(
    Category category,
  ) async {
    _setBusy(category.id, true);
    final result = await _categoryRepository.deleteCategory(category.id);
    _setBusy(category.id, false);
    switch (result) {
      case Ok():
        return Result.ok(
          CategoryDeleted(selectionCleared: _removeCategory(category.id)),
        );
      case Error(error: NotFoundException()):
        return Result.ok(
          CategoryAlreadyGone(selectionCleared: _removeCategory(category.id)),
        );
      case Error(error: ConflictException()):
        return const Result.ok(CategoryInUse());
      case Error(:final error):
        return Result.error(error);
    }
  }

  /// Removes [id] from the loaded list; returns whether it was selected.
  bool _removeCategory(int id) {
    _categories = [
      for (final c in _categories)
        if (c.id != id) c,
    ];
    final wasSelected = _categoryId == id;
    if (wasSelected) {
      _categoryId = null;
      fieldChanged(QuestionField.category);
    } else {
      notify();
    }
    return wasSelected;
  }

  void _clearSelectionIfMissing() {
    final selected = _categoryId;
    if (selected != null && _categories.every((c) => c.id != selected)) {
      _categoryId = null;
      _categoryGone = true;
      fieldChanged(QuestionField.category);
    }
  }

  Future<void> _reloadCategories() async {
    if (await _categoryRepository.getCategories() case Ok(:final value)) {
      _categories = value;
      _categoriesLoaded = true;
      notify();
    }
  }

  void _setBusy(int id, bool busy) {
    if (busy) {
      _busyCategoryIds.add(id);
    } else {
      _busyCategoryIds.remove(id);
    }
    notify();
  }

  void _set(QuestionField field, void Function() assign) {
    assign();
    fieldChanged(field);
  }

  QuestionType? _typeOf(int categoryId) {
    final found = _categories.where((c) => c.id == categoryId).firstOrNull;
    if (found != null) return found.type;
    final initial = this.initial;
    return initial != null && initial.categoryId == categoryId
        ? initial.questionType
        : null;
  }

  @override
  List<QuestionField> get fields => QuestionField.values;

  @override
  FieldIssue? validate(QuestionField field) => switch (field) {
    QuestionField.content => validateText(
      _content,
      required: true,
      max: QuestionLimits.contentMax,
    ),
    QuestionField.category =>
      _categoryId != null
          ? null
          : _categoryGone
          ? const MissingReferenceIssue()
          : const RequiredIssue(),
    QuestionField.answer => validateText(
      _answer,
      required: false,
      max: QuestionLimits.answerMax,
    ),
    QuestionField.rating => _rating == null ? const RequiredIssue() : null,
  };

  @override
  bool get isDirty {
    final initial = this.initial;
    if (initial == null) {
      return _content.trim().isNotEmpty ||
          _answer.trim().isNotEmpty ||
          _type != null ||
          _rating != null;
    }
    return _content.trim() != initial.content.trim() ||
        _answer.trim() != (initial.answer?.trim() ?? '') ||
        _categoryId != initial.categoryId ||
        _rating != initial.rating;
  }

  @override
  Future<Result<Question>> submit() {
    // Validated: required values are present.
    final input = QuestionInput(
      categoryId: _categoryId!,
      content: _content.trim(),
      answer: _answer,
      rating: _rating!,
    );
    final initial = this.initial;
    return initial == null
        ? _questionRepository.createQuestion(interviewId!, input)
        : _questionRepository.updateQuestion(initial.id, input);
  }

  /// After a 404 on save: reloads the categories to tell whether the
  /// category or the interview/question is gone. When the category is
  /// gone, the selection is cleared and the field shows why.
  Future<NotFoundCause> explainNotFound() async {
    final selected = _categoryId;
    final result = await _categoryRepository.getCategories();
    switch (result) {
      case Ok(:final value):
        _categories = value;
        _categoriesLoaded = true;
        if (selected != null && value.every((c) => c.id != selected)) {
          _categoryId = null;
          _categoryGone = true;
          setSubmitError(null);
          return NotFoundCause.category;
        }
        notify();
        return NotFoundCause.target;
      case Error():
        return NotFoundCause.unknown;
    }
  }

  Future<Result<void>> _loadCategories() async {
    final result = await _categoryRepository.getCategories();
    switch (result) {
      case Ok(:final value):
        _categories = value;
        _categoriesLoaded = true;
        notify();
        return const Result.ok(null);
      case Error(:final error):
        notify();
        return Result.error(error);
    }
  }

  Future<Result<AddCategoryOutcome>> _addCategory(String rawName) async {
    final type = _type;
    if (type == null) {
      return const Result.error(ValidationException());
    }
    final name = rawName.trim();
    if (_findByName(type, name) case final existing?) {
      return Result.ok(CategoryDuplicate(existing));
    }
    final result = await _categoryRepository.createCategory(type, name);
    switch (result) {
      case Ok(:final value):
        _categories = [..._categories, value];
        selectCategory(value);
        return Result.ok(CategoryAdded(value));
      case Error(error: ConflictException()):
        // Created elsewhere meanwhile: reload, then show the duplicate.
        final reloaded = await _categoryRepository.getCategories();
        if (reloaded case Ok(:final value)) {
          _categories = value;
          _categoriesLoaded = true;
          notify();
        }
        return Result.ok(
          CategoryDuplicate(
            _findByName(type, name) ??
                _findByName(type, name, ignoreCase: true),
          ),
        );
      case Error(:final error):
        return Result.error(error);
    }
  }

  Category? _findByName(
    QuestionType type,
    String name, {
    bool ignoreCase = false,
  }) {
    final wanted = ignoreCase ? name.toLowerCase() : name;
    return _categories.where((c) {
      final candidate = c.name.trim();
      return c.type == type &&
          (ignoreCase ? candidate.toLowerCase() : candidate) == wanted;
    }).firstOrNull;
  }

  @override
  void dispose() {
    loadCategories.dispose();
    addCategory.dispose();
    super.dispose();
  }
}
