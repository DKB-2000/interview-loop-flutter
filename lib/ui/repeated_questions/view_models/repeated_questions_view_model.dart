import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/repeated_question/repeated_question_repository.dart';
import '../../../data/repositories/similar_question/similar_question_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/question.dart';
import '../../../domain/models/repeated_question.dart';
import '../../../domain/models/similar_group.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// How screen 11 groups repetition (handoff 16 B).
enum RepeatedView {
  /// By category (batch 3; the default).
  category,

  /// Groups of similarly worded questions (candidates).
  similar,
}

/// View model for screen 11 (반복 질문). Lives as long as the shell, so the
/// view segment, the type filter and the "회사 1곳만 나온 것도 보기" switch
/// survive tab switches; all reset on app restart (decisions.md #46, #48).
///
/// Category view: the list is always loaded with `minCount=1` and split
/// locally into categories asked at 2+ companies and at 1 company, so the
/// switch is instant and the hidden count is known (decisions.md #43, #48).
///
/// Similar view: groups load on the first switch to it and are cached;
/// they are split by `companyCount` with the same switch (handoff 16 B).
class RepeatedQuestionsViewModel extends ChangeNotifier {
  RepeatedQuestionsViewModel({
    required this._repository,
    required this._similarRepository,
    this._clock = DateTime.now,
  }) {
    load = Command0(_load);
    loadGroups = Command0(_loadGroups);
  }

  /// `minCount` sent to the server: every category with a question.
  static const listMinCount = 1;

  /// Companies needed to count as "repeated across companies".
  static const repeatedCompanyMin = 2;

  final RepeatedQuestionRepository _repository;
  final SimilarQuestionRepository _similarRepository;
  final DateTime Function() _clock;

  /// Fetches the category list for the current [filter].
  late final Command0<void> load;

  /// Fetches the similar-question groups (`GET /similar-groups`).
  late final Command0<void> loadGroups;

  RepeatedView _view = RepeatedView.category;
  List<SimilarGroup> _groups = const [];
  bool _groupsLoaded = false;
  bool _groupsStarted = false;

  QuestionType? _filter;
  QuestionType? _shownFilter;
  List<RepeatedCategory> _items = const [];
  bool _showSingleCompany = false;
  bool _loaded = false;
  bool _disposed = false;
  bool _started = false;

  /// The selected segment (default [RepeatedView.category]).
  RepeatedView get view => _view;

  /// Every loaded group in server order, including one-company ones.
  UnmodifiableListView<SimilarGroup> get groups =>
      UnmodifiableListView(_groups);

  /// Groups asked at 2+ companies, in server order.
  List<SimilarGroup> get multiCompanyGroups => List.unmodifiable(
    _groups.where((g) => g.companyCount >= repeatedCompanyMin),
  );

  /// Groups asked at only one company, in server order.
  List<SimilarGroup> get singleCompanyGroups => List.unmodifiable(
    _groups.where((g) => g.companyCount < repeatedCompanyMin),
  );

  /// The group cards on screen: 2+ companies first, then (switch on)
  /// one-company ones.
  List<SimilarGroup> get visibleGroups => _showSingleCompany
      ? [...multiCompanyGroups, ...singleCompanyGroups]
      : multiCompanyGroups;

  /// One-company groups hidden by the switch (0 when it is on).
  int get hiddenGroupCount =>
      _showSingleCompany ? 0 : singleCompanyGroups.length;

  /// Whether the groups were loaded at least once.
  bool get groupsLoaded => _groupsLoaded;

  /// Whether a group load has started (lazy: first switch to the view).
  bool get groupsStarted => _groupsStarted;

  /// No groups at all (frame 6).
  bool get isGroupsEmpty => _groupsLoaded && _groups.isEmpty;

  /// Selected type; `null` = 전체.
  QuestionType? get filter => _filter;

  /// The filter of the data in [items] (differs from [filter] while a new
  /// filter loads).
  QuestionType? get shownFilter => _shownFilter;

  /// Every loaded category in server order (most asked first; ties: lower
  /// average), including one-company ones.
  UnmodifiableListView<RepeatedCategory> get items =>
      UnmodifiableListView(_items);

  /// Categories asked at 2+ companies, in server order.
  List<RepeatedCategory> get multiCompany => List.unmodifiable(
    _items.where((c) => c.companyCount >= repeatedCompanyMin),
  );

  /// Categories asked at only one company, in server order.
  List<RepeatedCategory> get singleCompany => List.unmodifiable(
    _items.where((c) => c.companyCount < repeatedCompanyMin),
  );

  /// Whether one-company categories are listed too (switch on).
  bool get showSingleCompany => _showSingleCompany;

  /// The cards on screen: 2+ companies first, then (switch on) one-company
  /// ones. A stable partition of the server order.
  List<RepeatedCategory> get visibleItems =>
      _showSingleCompany ? [...multiCompany, ...singleCompany] : multiCompany;

  /// One-company categories hidden by the switch (0 when it is on).
  int get hiddenCount => _showSingleCompany ? 0 : singleCompany.length;

  /// Whether a list was loaded at least once.
  bool get loaded => _loaded;

  /// Whether any load has started (the tab loads lazily on first visit).
  bool get started => _started;

  /// For "최근 {date}" (MM.dd this year, else yyyy.MM.dd).
  DateTime get today => _clock();

  /// No questions at all (전체 returned []): intro, chips and switch hide.
  bool get isEmptyAll => _loaded && _items.isEmpty && _shownFilter == null;

  /// Switches the segment. The first switch to [RepeatedView.similar]
  /// loads the groups; afterwards each view keeps its last data.
  void selectView(RepeatedView view) {
    if (view == _view) return;
    _view = view;
    _notify();
    if (view == RepeatedView.similar && !_groupsStarted) {
      loadGroups.execute().ignore();
    }
  }

  /// Pull-to-refresh and tab re-selection: refetches the visible view only.
  Future<void> refreshVisible() => switch (_view) {
    RepeatedView.category => load.execute(),
    RepeatedView.similar => loadGroups.execute(),
  };

  /// After a change in 12, the group detail or 09: refetches the categories
  /// and, once they were loaded, the groups.
  Future<void> refreshAfterChange() async {
    await Future.wait([
      load.execute(),
      if (_groupsStarted) loadGroups.execute(),
    ]);
  }

  /// Shows or hides one-company categories and groups. Never refetches.
  void setShowSingleCompany(bool value) {
    if (value == _showSingleCompany) return;
    _showSingleCompany = value;
    _notify();
  }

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
      result = await _repository.getRepeatedCategories(
        type: filter,
        minCount: listMinCount,
      );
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

  Future<Result<void>> _loadGroups() async {
    _groupsStarted = true;
    final result = await _similarRepository.getSimilarGroups();
    switch (result) {
      case Ok(:final value):
        _groups = value;
        _groupsLoaded = true;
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
    loadGroups.dispose();
    super.dispose();
  }
}
