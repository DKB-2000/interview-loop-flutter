import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/repeated_question/repeated_question_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/question.dart';
import '../../../domain/models/repeated_question.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// View model for screen 11 (반복 질문, per category). Lives as long as the
/// shell, so the type filter survives tab switches.
class RepeatedQuestionsViewModel extends ChangeNotifier {
  RepeatedQuestionsViewModel({
    required this._repository,
    this._clock = DateTime.now,
  }) {
    load = Command0(_load);
  }

  final RepeatedQuestionRepository _repository;
  final DateTime Function() _clock;

  /// Fetches the list for the current [filter].
  late final Command0<void> load;

  QuestionType? _filter;
  QuestionType? _shownFilter;
  List<RepeatedCategory> _items = const [];
  bool _loaded = false;
  bool _disposed = false;
  bool _started = false;

  /// Selected type; `null` = 전체.
  QuestionType? get filter => _filter;

  /// The filter of the data in [items] (differs from [filter] while a new
  /// filter loads).
  QuestionType? get shownFilter => _shownFilter;

  /// Categories in server order (most asked first; ties: lower average).
  UnmodifiableListView<RepeatedCategory> get items =>
      UnmodifiableListView(_items);

  /// Whether a list was loaded at least once.
  bool get loaded => _loaded;

  /// Whether any load has started (the tab loads lazily on first visit).
  bool get started => _started;

  /// For "최근 {date}" (MM.dd this year, else yyyy.MM.dd).
  DateTime get today => _clock();

  /// Nothing repeated at all (전체 returned []): intro and chips hide.
  bool get isEmptyAll => _loaded && _items.isEmpty && _shownFilter == null;

  /// Changes the type filter and refetches.
  Future<void> selectFilter(QuestionType? type) async {
    if (type == _filter && _loaded) return;
    _filter = type;
    _notify();
    // A running load notices the new filter and fetches again.
    if (!load.running) await load.execute();
  }

  /// Retry after an error. A 400 (bad `type`/`minCount`) resets the filter
  /// to 전체 first (handoff 11).
  Future<void> retry() async {
    if (load.result case Error(error: ValidationException())) {
      _filter = null;
    }
    await load.execute();
  }

  Future<Result<void>> _load() async {
    _started = true;
    QuestionType? filter;
    Result<List<RepeatedCategory>> result;
    do {
      filter = _filter;
      result = await _repository.getRepeatedCategories(type: filter);
    } while (filter != _filter && !_disposed);
    switch (result) {
      case Ok(:final value):
        _items = value;
        _shownFilter = filter;
        _loaded = true;
        _notify();
        return const Result.ok(null);
      case Error(:final error):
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
