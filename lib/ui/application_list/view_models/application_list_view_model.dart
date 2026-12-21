import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/application/application_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/application.dart';
import '../../../domain/models/application_query.dart';
import '../../../utils/result.dart';

/// Status of the first page.
enum ListLoadStatus { loading, success, failure }

/// View model for screen 04 (지원 내역 목록).
///
/// Paging state does not fit the single-flight `Command` (a filter change
/// must start a new request while the old one is still running), so this
/// view model exposes an immutable snapshot through getters plus command
/// methods, and ignores stale responses with a request generation counter.
class ApplicationListViewModel extends ChangeNotifier {
  ApplicationListViewModel({
    required this._applicationRepository,
    this._clock = DateTime.now,
  });

  final ApplicationRepository _applicationRepository;
  final DateTime Function() _clock;

  ApplicationFilter _filter = const ApplicationFilter();
  List<Application> _items = const [];
  int _totalElements = 0;
  int _lastPage = -1;
  bool _hasNext = false;
  ListLoadStatus _status = ListLoadStatus.loading;
  AppException? _failure;
  bool _loadingMore = false;
  bool _loadMoreFailed = false;
  int _generation = 0;
  bool _disposed = false;

  ApplicationFilter get filter => _filter;
  UnmodifiableListView<Application> get items => UnmodifiableListView(_items);
  int get totalElements => _totalElements;
  bool get hasNext => _hasNext;
  ListLoadStatus get status => _status;

  /// The first-page failure, when [status] is [ListLoadStatus.failure].
  AppException? get failure => _failure;

  /// Whether the first-page failure was a 400 (invalid filter/sort).
  bool get isInvalidFilter => _failure is ValidationException;
  bool get loadingMore => _loadingMore;
  bool get loadMoreFailed => _loadMoreFailed;

  /// Today's date, for deadline D-day labels.
  DateTime get today => _clock();

  /// Loads page 0 with the current filter, showing the loading state.
  Future<void> load() => _loadFirstPage(showLoading: true);

  /// Reloads page 0 while keeping the current content (pull-to-refresh).
  Future<void> refresh() => _loadFirstPage(showLoading: false);

  /// Loads the next page if there is one and nothing is in flight.
  Future<void> loadMore() async {
    if (_status != ListLoadStatus.success || !_hasNext || _loadingMore) {
      return;
    }
    final generation = _generation;
    _loadingMore = true;
    _loadMoreFailed = false;
    _notify();

    final result = await _applicationRepository.getApplications(
      filter: _filter,
      page: _lastPage + 1,
    );
    if (generation != _generation || _disposed) return;

    _loadingMore = false;
    switch (result) {
      case Ok(:final value):
        _items = [..._items, ...value.items];
        _lastPage = value.page;
        _hasNext = value.hasNext;
        _totalElements = value.totalElements;
      case Error():
        _loadMoreFailed = true;
    }
    _notify();
  }

  /// Sets the result filter (`null` = 전체) and reloads from page 0.
  Future<void> selectResult(ApplicationResult? result) =>
      _applyFilter(_filter.withResult(result));

  /// Sets the stage filter (`null` = 전체) and reloads from page 0.
  Future<void> selectStage(StageType? stageType) =>
      _applyFilter(_filter.withStageType(stageType));

  /// Sets the sort and reloads from page 0.
  Future<void> selectSort(ApplicationSort sort) =>
      _applyFilter(_filter.withSort(sort));

  /// Resets result, stage and sort to their defaults and reloads.
  Future<void> resetFilters() => _applyFilter(const ApplicationFilter());

  Future<void> _applyFilter(ApplicationFilter filter) async {
    if (filter == _filter) return;
    _filter = filter;
    await load();
  }

  Future<void> _loadFirstPage({required bool showLoading}) async {
    final generation = ++_generation;
    _loadingMore = false;
    _loadMoreFailed = false;
    if (showLoading) {
      _status = ListLoadStatus.loading;
      _failure = null;
      _notify();
    }

    final result = await _applicationRepository.getApplications(
      filter: _filter,
      page: 0,
    );
    if (generation != _generation || _disposed) return;

    switch (result) {
      case Ok(:final value):
        _items = value.items;
        _lastPage = value.page;
        _hasNext = value.hasNext;
        _totalElements = value.totalElements;
        _status = ListLoadStatus.success;
        _failure = null;
      case Error(:final error):
        _items = const [];
        _hasNext = false;
        _totalElements = 0;
        _status = ListLoadStatus.failure;
        _failure = error is AppException
            ? error
            : UnexpectedResponseException('$error');
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
