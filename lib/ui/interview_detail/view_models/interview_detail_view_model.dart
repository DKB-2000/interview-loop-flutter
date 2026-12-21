import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/application/application_repository.dart';
import '../../../data/repositories/interview/interview_repository.dart';
import '../../../data/repositories/question/question_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/interview.dart';
import '../../../domain/models/interview_context.dart';
import '../../../domain/models/question.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// What screen 07 reports to 05 when it closes.
enum InterviewDetailOutcome { unchanged, changed, deleted }

/// View model for screen 07 (면접 상세).
class InterviewDetailViewModel extends ChangeNotifier {
  InterviewDetailViewModel({
    required this.applicationId,
    required this.interviewId,
    required this._interviewRepository,
    required this._questionRepository,
    required this._applicationRepository,
    this._companyName,
    this._position,
    Interview? preloaded,
  }) : _interview = preloaded {
    load = Command0(_load);
    loadQuestions = Command0(_loadQuestions);
    delete = Command0(_delete);
  }

  final int applicationId;
  final int interviewId;
  final InterviewRepository _interviewRepository;
  final QuestionRepository _questionRepository;
  final ApplicationRepository _applicationRepository;

  /// Loads the interview (and the company when it was not passed in).
  late final Command0<void> load;

  /// Loads the questions (independent section with its own states).
  late final Command0<void> loadQuestions;

  /// `DELETE …/interviews/{id}`. 404 counts as success (already gone).
  late final Command0<void> delete;

  Interview? _interview;
  String? _companyName;
  String? _position;
  List<Question> _questions = const [];
  bool _questionsLoaded = false;
  bool _notFound = false;
  bool _changed = false;
  bool _deleted = false;
  bool _disposed = false;

  /// The interview, or `null` before the first successful load.
  Interview? get interview => _interview;

  /// From 05's application, or fetched as a fallback.
  String? get companyName => _companyName;
  String? get position => _position;

  /// Questions in input order (API order; never re-sorted).
  UnmodifiableListView<Question> get questions =>
      UnmodifiableListView(_questions);

  bool get questionsLoaded => _questionsLoaded;

  /// The interview answered 404 (full-screen not-found state).
  bool get isNotFound => _notFound;

  /// What to report to 05 on close.
  InterviewDetailOutcome get outcome => _deleted
      ? InterviewDetailOutcome.deleted
      : (_changed || _notFound)
      ? InterviewDetailOutcome.changed
      : InterviewDetailOutcome.unchanged;

  /// Context passed to 09 / 10, or `null` before the interview loads.
  InterviewContext? get questionContext {
    final interview = _interview;
    if (interview == null) return null;
    return InterviewContext(
      applicationId: applicationId,
      interviewId: interviewId,
      companyName: _companyName ?? '',
      round: interview.round,
      interviewedAt: interview.interviewedAt,
      format: interview.format,
    );
  }

  /// Starts both loads in parallel (first open and pull-to-refresh).
  Future<void> loadAll() =>
      Future.wait([load.execute(), loadQuestions.execute()]);

  /// Shows an interview saved by form 08.
  void applyEditedInterview(Interview interview) {
    if (interview.id != interviewId) return;
    _interview = interview;
    _changed = true;
    _notify();
  }

  /// Appends a question created by form 10 (no refetch needed).
  void addQuestion(Question question) {
    _questions = [..._questions, question];
    _changed = true;
    _notify();
  }

  /// Marks the screen changed after 09 edited or deleted a question.
  void markChanged() {
    _changed = true;
    _notify();
  }

  Future<Result<void>> _load() async {
    final company = _companyName == null ? _loadCompany() : null;
    final result = await _interviewRepository.getInterview(
      applicationId,
      interviewId,
    );
    await company;
    switch (result) {
      case Ok(:final value):
        _interview = value;
      case Error(:final error):
        if (error is NotFoundException) _notFound = true;
    }
    _notify();
    return _asVoid(result);
  }

  /// Fallback when 07 was opened without the application (API gap 2).
  /// Failures are silent: the header just omits the company line.
  Future<void> _loadCompany() async {
    final result = await _applicationRepository.getApplication(applicationId);
    if (result case Ok(:final value)) {
      _companyName = value.companyName;
      _position = value.position;
    }
  }

  Future<Result<void>> _loadQuestions() async {
    final result = await _questionRepository.getQuestions(interviewId);
    switch (result) {
      case Ok(:final value):
        _questions = value;
        _questionsLoaded = true;
      case Error():
        break;
    }
    _notify();
    return _asVoid(result);
  }

  Future<Result<void>> _delete() async {
    final result = await _interviewRepository.deleteInterview(
      applicationId,
      interviewId,
    );
    switch (result) {
      case Ok() || Error(error: NotFoundException()):
        _deleted = true;
        _notify();
        return const Result.ok(null);
      case Error():
        _notify();
        return result;
    }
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
    loadQuestions.dispose();
    delete.dispose();
    super.dispose();
  }
}
