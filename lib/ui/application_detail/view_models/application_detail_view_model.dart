import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/application/application_repository.dart';
import '../../../data/repositories/interview/interview_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/application.dart';
import '../../../domain/models/application_query.dart';
import '../../../domain/models/interview.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// What the detail screen reports back to the list when it closes.
enum ApplicationDetailOutcome { unchanged, changed, deleted }

/// View model for screen 05 (지원 내역 상세).
class ApplicationDetailViewModel extends ChangeNotifier {
  ApplicationDetailViewModel({
    required this.applicationId,
    required this._applicationRepository,
    required this._interviewRepository,
    this._clock = DateTime.now,
  }) {
    load = Command0(_load);
    loadInterviews = Command0(_loadInterviews);
    changeResult = Command1(_changeResult);
    changeStage = Command1(_changeStage);
    delete = Command0(_delete);
  }

  final int applicationId;
  final ApplicationRepository _applicationRepository;
  final InterviewRepository _interviewRepository;
  final DateTime Function() _clock;

  /// Loads the application (header, status card, info).
  late final Command0<void> load;

  /// Loads the interview list (independent section with its own states).
  late final Command0<void> loadInterviews;

  /// `PATCH …/result`.
  late final Command1<void, ApplicationResult> changeResult;

  /// `PATCH …/stage`. On 409 the application is re-fetched and the command
  /// still ends with a `ConflictException` so the view can explain it.
  late final Command1<void, StageChange> changeStage;

  /// `DELETE …`.
  late final Command0<void> delete;

  Application? _application;
  List<Interview> _interviews = const [];
  bool _interviewsLoaded = false;
  bool _notFound = false;
  bool _changed = false;
  bool _deleted = false;
  bool _disposed = false;

  /// The loaded application, or `null` before the first successful load.
  Application? get application => _application;

  /// Interviews, newest first (the API returns oldest first).
  UnmodifiableListView<Interview> get interviews =>
      UnmodifiableListView(_interviews);

  /// Whether the interview list has loaded at least once.
  bool get interviewsLoaded => _interviewsLoaded;

  /// Whether any call answered 404 (shows the full-screen 404 state).
  bool get isNotFound => _notFound;

  /// What to report to the list screen on close.
  ApplicationDetailOutcome get outcome => _deleted
      ? ApplicationDetailOutcome.deleted
      : (_changed || _notFound)
      ? ApplicationDetailOutcome.changed
      : ApplicationDetailOutcome.unchanged;

  /// Today's date, for the deadline D-day label.
  DateTime get today => _clock();

  /// Round to suggest for a new interview: one after the highest so far.
  int get nextInterviewRound =>
      _interviews.fold(0, (max, i) => i.round > max ? i.round : max) + 1;

  /// Shows an application saved by the edit form (06) and marks the screen
  /// changed so the list refreshes.
  void applyEditedApplication(Application application) {
    if (application.id != applicationId) return;
    _application = application;
    _changed = true;
    _notify();
  }

  /// Starts both loads in parallel (first open and pull-to-refresh).
  Future<void> loadAll() =>
      Future.wait([load.execute(), loadInterviews.execute()]);

  Future<Result<void>> _load() async {
    final result = await _applicationRepository.getApplication(applicationId);
    switch (result) {
      case Ok(:final value):
        _application = value;
      case Error(:final error):
        _markNotFound(error);
    }
    _notify();
    return _asVoid(result);
  }

  Future<Result<void>> _loadInterviews() async {
    final result = await _interviewRepository.getInterviews(applicationId);
    switch (result) {
      case Ok(:final value):
        _interviews = value.reversed.toList(growable: false);
        _interviewsLoaded = true;
      case Error(:final error):
        _markNotFound(error);
    }
    _notify();
    return _asVoid(result);
  }

  Future<Result<void>> _changeResult(ApplicationResult newResult) async {
    final result = await _applicationRepository.changeResult(
      applicationId,
      newResult,
    );
    switch (result) {
      case Ok(:final value):
        _application = value;
        _changed = true;
      case Error(:final error):
        _markNotFound(error);
    }
    _notify();
    return _asVoid(result);
  }

  Future<Result<void>> _changeStage(StageChange change) async {
    final result = await _applicationRepository.changeStage(
      applicationId,
      change,
    );
    switch (result) {
      case Ok(:final value):
        _application = value;
        _changed = true;
      case Error(error: ConflictException()):
        // Stale screen: the result became final elsewhere. Refresh so the
        // locked state shows, then report the conflict.
        final refreshed = await _applicationRepository.getApplication(
          applicationId,
        );
        if (refreshed case Ok(:final value)) {
          _application = value;
          _changed = true;
        }
      case Error(:final error):
        _markNotFound(error);
    }
    _notify();
    return _asVoid(result);
  }

  Future<Result<void>> _delete() async {
    final result = await _applicationRepository.deleteApplication(
      applicationId,
    );
    switch (result) {
      case Ok():
        _deleted = true;
      case Error(:final error):
        _markNotFound(error);
    }
    _notify();
    return result;
  }

  void _markNotFound(Exception error) {
    if (error is NotFoundException) _notFound = true;
  }

  Result<void> _asVoid<T>(Result<T> result) => switch (result) {
    Ok() => const Result.ok(null),
    Error(:final error) => Result.error(error),
  };

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    load.dispose();
    loadInterviews.dispose();
    changeResult.dispose();
    changeStage.dispose();
    delete.dispose();
    super.dispose();
  }
}
