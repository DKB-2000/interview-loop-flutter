import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/similar_question/similar_question_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/similar_question.dart';
import '../../../utils/result.dart';

/// What the "비슷한 질문 후보" section shows (handoff 16, A).
enum SimilarSectionStatus {
  /// Header + 2 skeleton cards.
  loading,

  /// "비슷한 질문을 찾고 있어요" box with 다시 확인: the server has not
  /// computed this question's vector yet.
  pending,

  /// Candidates, or the Empty box when [SimilarQuestionsViewModel.items] is
  /// empty.
  ready,

  /// Inline error box with 다시 시도.
  error,
}

/// The "비슷한 질문 후보" section of screen 09. Owned by
/// `QuestionDetailViewModel`, which calls [load] for the shown question.
///
/// Never blocks 09: every failure stays in [status].
class SimilarQuestionsViewModel extends ChangeNotifier {
  SimilarQuestionsViewModel({
    required this._repository,
    this.autoRetryDelay = defaultAutoRetryDelay,
  });

  /// Delay of the one automatic refetch while `PENDING` (handoff 16 States).
  static const defaultAutoRetryDelay = Duration(seconds: 5);

  /// Candidates shown before "더 보기".
  static const collapsedCount = 3;

  final SimilarQuestionRepository _repository;
  final Duration autoRetryDelay;

  int? _questionId;
  SimilarSectionStatus _status = SimilarSectionStatus.loading;
  List<SimilarQuestion> _items = const [];
  bool _expanded = false;
  bool _checking = false;
  bool _autoRetried = false;
  int _generation = 0;
  Timer? _autoRetry;
  bool _disposed = false;

  SimilarSectionStatus get status => _status;

  /// Every candidate in server order, without the current question.
  List<SimilarQuestion> get items => _items;

  /// Candidates to show: the first [collapsedCount], or all when expanded.
  List<SimilarQuestion> get visibleItems =>
      _expanded ? _items : _items.take(collapsedCount).toList(growable: false);

  /// Candidates behind "후보 {n}개 더 보기" (0 = no button).
  int get hiddenCount =>
      _items.length > collapsedCount ? _items.length - collapsedCount : 0;

  /// Whether "더 보기" was tapped (shows "접기").
  bool get expanded => _expanded;

  /// A 다시 확인 refetch is running (the pending box stays, button
  /// disabled).
  bool get checking => _checking;

  /// Loads the section for [questionId] from scratch (first open, pager,
  /// content edited): skeleton, collapsed, a fresh automatic retry.
  Future<void> load(int questionId) {
    _questionId = questionId;
    _autoRetry?.cancel();
    _autoRetry = null;
    _status = SimilarSectionStatus.loading;
    _items = const [];
    _expanded = false;
    _checking = false;
    _autoRetried = false;
    _notify();
    return _fetch();
  }

  /// Refetches without the skeleton (e.g. after returning from a deeper
  /// screen that changed something). Does nothing before [load].
  Future<void> refresh() {
    if (_questionId == null) return Future.value();
    return _fetch();
  }

  /// 다시 시도 (error box): skeleton, then refetch.
  Future<void> retry() {
    final id = _questionId;
    if (id == null) return Future.value();
    _status = SimilarSectionStatus.loading;
    _notify();
    return _fetch();
  }

  /// 다시 확인 (pending box): keeps the box, disables its button, refetches.
  Future<void> recheck() {
    if (_questionId == null || _checking) return Future.value();
    _checking = true;
    _notify();
    return _fetch();
  }

  /// "더 보기" / "접기".
  void toggleExpanded() {
    if (hiddenCount == 0) return;
    _expanded = !_expanded;
    _notify();
  }

  Future<void> _fetch() async {
    final id = _questionId;
    if (id == null) return;
    final generation = ++_generation;
    final result = await _repository.getSimilarQuestions(id);
    if (_disposed || generation != _generation) return; // Superseded.
    _checking = false;
    if (result case Ok(value: SimilarQuestions(status: SimilarStatus.ready))) {
      _autoRetry?.cancel();
      _autoRetry = null;
    }
    switch (result) {
      case Ok(value: SimilarQuestions(status: SimilarStatus.pending)):
        _status = SimilarSectionStatus.pending;
        _items = const [];
        _expanded = false;
        _scheduleAutoRetry();
      case Ok(:final value):
        _status = SimilarSectionStatus.ready;
        _items = value.items
            .where((item) => item.questionId != id) // Defensive.
            .toList(growable: false);
        if (hiddenCount == 0) _expanded = false;
      case Error(error: NotFoundException()):
        // The question may have just been deleted; 09's own flow handles
        // it. The section shows Empty.
        _status = SimilarSectionStatus.ready;
        _items = const [];
        _expanded = false;
      case Error():
        _status = SimilarSectionStatus.error;
    }
    _notify();
  }

  /// One automatic refetch per [load], [autoRetryDelay] after the first
  /// `PENDING` (a 다시 확인 in between does not cancel it). Still pending
  /// after it, the box and its 다시 확인 button stay.
  void _scheduleAutoRetry() {
    if (_autoRetried) return;
    _autoRetried = true;
    _autoRetry = Timer(autoRetryDelay, () {
      _autoRetry = null;
      if (_status == SimilarSectionStatus.pending) _fetch().ignore();
    });
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _autoRetry?.cancel();
    super.dispose();
  }
}
