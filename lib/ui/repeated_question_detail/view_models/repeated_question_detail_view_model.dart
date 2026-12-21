import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/repeated_question/repeated_question_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/question.dart';
import '../../../domain/models/repeated_question.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// View model for screen 12 (반복 질문 상세 — one category).
///
/// The response has no category header (API gap 1), so [categoryName] and
/// [questionType] come from the caller (11 or 09).
class RepeatedQuestionDetailViewModel extends ChangeNotifier {
  RepeatedQuestionDetailViewModel({
    required this.categoryId,
    required this.categoryName,
    required this.questionType,
    required this._repository,
    CategorySummary? initialSummary,
  }) : _summary = initialSummary {
    load = Command0(_load);
  }

  final int categoryId;
  final String categoryName;
  final QuestionType questionType;
  final RepeatedQuestionRepository _repository;

  /// `GET /repeated-questions/{categoryId}`.
  late final Command0<void> load;

  List<CategoryQuestion> _questions = const [];
  CategorySummary? _summary;
  bool _loaded = false;
  bool _notFound = false;
  bool _changed = false;
  bool _disposed = false;

  /// Newest interview first (API order; never re-sorted).
  UnmodifiableListView<CategoryQuestion> get questions =>
      UnmodifiableListView(_questions);

  /// From 11's card at first, then recomputed from the list (distinct
  /// company names, like the server). `null` while unknown or when empty.
  CategorySummary? get summary => _summary;

  bool get loaded => _loaded;
  bool get isNotFound => _notFound;

  /// Whether a question changed in 09 (11 refetches).
  bool get changed => _changed;

  /// After 09 reported a change: refetch and recompute.
  Future<void> refreshAfterChange() async {
    _changed = true;
    await load.execute();
  }

  Future<Result<void>> _load() async {
    final result = await _repository.getCategoryQuestions(categoryId);
    switch (result) {
      case Ok(:final value):
        _questions = value;
        _summary = CategorySummary.fromQuestions(value);
        _loaded = true;
        _notFound = false;
        _notify();
        return const Result.ok(null);
      case Error(:final error):
        if (error is NotFoundException) _notFound = true;
        _notify();
        return Result.error(error);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    load.dispose();
    super.dispose();
  }
}
