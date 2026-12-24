import 'package:flutter/foundation.dart';

import '../../../data/repositories/question/question_repository.dart';
import '../../../data/repositories/repeated_question/repeated_question_repository.dart';
import '../../../data/repositories/similar_question/similar_question_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/interview_context.dart';
import '../../../domain/models/question.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import 'similar_questions_view_model.dart';

/// View model for screen 09 (질문 기록 상세).
///
/// Opened from 07 with the interview's [sequence] (pager over one interview)
/// or from 12 with [fromCategoryId] (no pager, no link card for that
/// category). Candidates opened from the "비슷한 질문 후보" section have
/// neither (no pager, link card shown normally).
class QuestionDetailViewModel extends ChangeNotifier {
  QuestionDetailViewModel({
    required int questionId,
    required this.interviewContext,
    required this._questionRepository,
    required this._repeatedQuestionRepository,
    required SimilarQuestionRepository similarQuestionRepository,
    Duration similarAutoRetryDelay =
        SimilarQuestionsViewModel.defaultAutoRetryDelay,
    List<Question> sequence = const [],
    Question? preloaded,
    this.fromCategoryId,
  }) : _questionId = questionId,
       _sequence = [...sequence],
       _question =
           preloaded ?? sequence.where((q) => q.id == questionId).firstOrNull,
       similar = SimilarQuestionsViewModel(
         repository: similarQuestionRepository,
         autoRetryDelay: similarAutoRetryDelay,
       ) {
    load = Command0(_load);
    delete = Command0(_delete);
  }

  final QuestionRepository _questionRepository;
  final RepeatedQuestionRepository _repeatedQuestionRepository;

  /// Where the question was asked (passed by the caller; API gap 1).
  final InterviewContext interviewContext;

  /// Set when opened from 12 for this category.
  final int? fromCategoryId;

  /// The "비슷한 질문 후보" section, loaded after the question in parallel
  /// with the link count.
  final SimilarQuestionsViewModel similar;

  /// Fetches the current question. With preloaded data it refreshes
  /// silently.
  late final Command0<void> load;

  /// `DELETE /questions/{id}`. 404 counts as success (already gone).
  late final Command0<void> delete;

  int _questionId;
  final List<Question> _sequence;
  Question? _question;
  bool _notFound = false;
  bool _changed = false;
  bool _disposed = false;
  int? _linkCount;
  int? _linkCategoryId;

  int get questionId => _questionId;

  /// The question, or `null` before it loads.
  Question? get question => _question;

  bool get isNotFound => _notFound;

  /// Whether the question was edited or deleted (07 / 12 reload).
  bool get changed => _changed;

  /// Whether the pager is shown (opened from 07 with more than one).
  bool get hasPager => _sequence.length > 1;

  /// 1-based position in the sequence, or `null` without one.
  int? get position {
    final index = _sequence.indexWhere((q) => q.id == _questionId);
    return index < 0 ? null : index + 1;
  }

  int get total => _sequence.length;

  bool get hasPrevious => (position ?? 1) > 1;
  bool get hasNext => position != null && position! < total;

  /// Other companies that asked a question in this category, or `null` when
  /// the link card is hidden (unknown, loading, failed, or opened from 12
  /// for the same category).
  int? get linkCount {
    final question = _question;
    if (question == null || question.categoryId == fromCategoryId) return null;
    if (_linkCategoryId != question.categoryId) return null;
    final count = _linkCount;
    return count == null || count == 0 ? null : count;
  }

  /// First open: fetch (or refresh) the question, then the link count and
  /// the similar candidates.
  Future<void> start() async {
    if (_question != null) {
      _fetchLinkCount().ignore();
      similar.load(_questionId).ignore();
    }
    await load.execute();
  }

  /// Shows the previous / next question of the interview in place.
  void showPrevious() => _showAt((position ?? 1) - 2);
  void showNext() => _showAt(position ?? total);

  void _showAt(int index) {
    if (index < 0 || index >= _sequence.length) return;
    final target = _sequence[index];
    _questionId = target.id;
    _question = target;
    _notFound = false;
    _notify();
    _fetchLinkCount().ignore();
    similar.load(target.id).ignore();
    load.execute().ignore();
  }

  /// Shows a question saved by form 10. A content edit refetches the
  /// similar section (the server recomputes the vector, so it may answer
  /// `PENDING`).
  void applyEdited(Question question) {
    if (question.id != _questionId) return;
    final categoryChanged = question.categoryId != _question?.categoryId;
    final contentChanged = question.content != _question?.content;
    _setQuestion(question);
    _changed = true;
    _notify();
    if (categoryChanged) _fetchLinkCount().ignore();
    if (contentChanged) similar.load(question.id).ignore();
  }

  /// Something changed deeper in the stack (09 opened from 12 or from a
  /// similar candidate): refresh, keeping the section's content until the
  /// new answer arrives.
  Future<void> refreshAfterChange() async {
    _changed = true;
    await load.execute();
    await Future.wait([_fetchLinkCount(), similar.refresh()]);
  }

  void _setQuestion(Question question) {
    _question = question;
    final index = _sequence.indexWhere((q) => q.id == question.id);
    if (index >= 0) _sequence[index] = question;
  }

  Future<Result<void>> _load() async {
    final id = _questionId;
    final hadQuestion = _question?.id == id;
    final previousCategory = _question?.categoryId;
    final result = await _questionRepository.getQuestion(id);
    if (id != _questionId) return const Result.ok(null); // Paged away.
    switch (result) {
      case Ok(:final value):
        _setQuestion(value);
        _notFound = false;
        if (!hadQuestion || previousCategory != value.categoryId) {
          _fetchLinkCount().ignore();
        }
        if (!hadQuestion) similar.load(id).ignore();
      case Error(error: NotFoundException()):
        _notFound = true;
        _changed = true;
      case Error():
        break;
    }
    _notify();
    return switch (result) {
      Ok() => const Result.ok(null),
      Error(:final error) => Result.error(error),
    };
  }

  /// "다른 회사 n곳": distinct company names other than this interview's
  /// company (the server's companyCount also counts distinct names).
  /// Failures are silent.
  Future<void> _fetchLinkCount() async {
    final question = _question;
    if (question == null || question.categoryId == fromCategoryId) return;
    final categoryId = question.categoryId;
    final result = await _repeatedQuestionRepository.getCategoryQuestions(
      categoryId,
    );
    if (_question?.categoryId != categoryId) return; // Moved on.
    switch (result) {
      case Ok(:final value):
        _linkCategoryId = categoryId;
        _linkCount = {
          for (final item in value)
            if (item.companyName != interviewContext.companyName)
              item.companyName,
        }.length;
      case Error():
        _linkCategoryId = null;
        _linkCount = null;
    }
    _notify();
  }

  Future<Result<void>> _delete() async {
    final result = await _questionRepository.deleteQuestion(_questionId);
    switch (result) {
      case Ok() || Error(error: NotFoundException()):
        _changed = true;
        _notify();
        return const Result.ok(null);
      case Error():
        _notify();
        return result;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    load.dispose();
    delete.dispose();
    similar.dispose();
    super.dispose();
  }
}
