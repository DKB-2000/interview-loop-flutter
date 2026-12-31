import 'package:flutter/foundation.dart';

import '../../../data/repositories/weakness_note/weakness_note_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/weakness_note.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Segments of screen 13.
enum PrepFilter { todo, done, all }

/// Sort orders of screen 13. Ties end with the question id, so the order
/// never depends on the server's.
enum WeaknessSort {
  /// Most companies, then the lowest rating, then the most recent.
  mostRepeated,

  /// Lowest rating, then the most recent.
  lowestRating,

  /// Most recent interview.
  mostRecent;

  int compare(WeaknessNote a, WeaknessNote b) {
    final companies = b.companyCount.compareTo(a.companyCount);
    final rating = a.question.rating.compareTo(b.question.rating);
    final date = b.question.interviewedAt.compareTo(a.question.interviewedAt);
    final id = b.question.questionId.compareTo(a.question.questionId);
    final keys = switch (this) {
      mostRepeated => [companies, rating, date, id],
      lowestRating => [rating, date, id],
      mostRecent => [date, id],
    };
    return keys.firstWhere((key) => key != 0, orElse: () => 0);
  }
}

/// Why a prep status change did not stick.
sealed class PrepareFailure {
  const PrepareFailure();
}

/// The request failed; the item shows its old status again.
final class PrepareNotSaved extends PrepareFailure {
  const PrepareNotSaved({required this.attempted});

  /// The status that was not saved (for a retry).
  final bool attempted;
}

/// The question was deleted elsewhere; the item was removed.
final class PrepareQuestionGone extends PrepareFailure {
  const PrepareQuestionGone();
}

/// View model for screen 13 (약점 노트). Lives as long as the shell, so the
/// segment and the sort survive tab switches.
///
/// The server sends the full list; counts, segments and sorting are computed
/// here.
class WeaknessNoteViewModel extends ChangeNotifier {
  WeaknessNoteViewModel({
    required this._repository,
    this._clock = DateTime.now,
  }) {
    load = Command0(_load);
  }

  final WeaknessNoteRepository _repository;
  final DateTime Function() _clock;

  /// State of the list request. Start it with [refresh].
  late final Command0<void> load;

  List<WeaknessNote> _items = const [];
  bool _loaded = false;
  bool _disposed = false;
  PrepFilter _filter = PrepFilter.todo;
  WeaknessSort _sort = WeaknessSort.mostRepeated;

  Future<void> _running = Future.value();
  bool _reloadAgain = false;

  /// The running status change of each question.
  final _saving = <int, _Saving>{};

  /// Changes the server confirmed since the running list request was sent
  /// (`null` = the question is gone). Its answer may be older than them.
  var _settled = <int, bool?>{};

  PrepFilter get filter => _filter;
  WeaknessSort get sort => _sort;

  /// Whether a list was loaded at least once.
  bool get loaded => _loaded;

  /// Nothing is rated 1–2 (frame 4).
  bool get isEmpty => _loaded && _items.isEmpty;

  int get total => _items.length;
  int get doneCount => _items.where((note) => note.prepared).length;
  int get todoCount => total - doneCount;

  /// The cards of the selected segment, in the selected order.
  List<WeaknessNote> get visibleItems => List.unmodifiable(
    _items
        .where(
          (note) => switch (_filter) {
            PrepFilter.todo => !note.prepared,
            PrepFilter.done => note.prepared,
            PrepFilter.all => true,
          },
        )
        .toList()
      ..sort(_sort.compare),
  );

  /// For the interview date (MM.dd this year, else yyyy.MM.dd).
  DateTime get today => _clock();

  void selectFilter(PrepFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    _notify();
  }

  void selectSort(WeaknessSort sort) {
    if (sort == _sort) return;
    _sort = sort;
    _notify();
  }

  /// Loads the list, keeping the current one on screen. A call during a
  /// running request fetches once more: that answer may already be old.
  Future<void> refresh() {
    if (load.running) {
      _reloadAgain = true;
      return _running;
    }
    return _running = load.execute();
  }

  /// Shows the new status at once and saves it.
  ///
  /// There is one request per question at a time. A change made while one is
  /// running is sent after it (only the last one counts), and the first
  /// call reports the outcome. `null` = saved, or nothing to report.
  Future<PrepareFailure?> setPrepared(
    int questionId, {
    required bool prepared,
  }) async {
    final current = _find(questionId);
    if (current == null || current.prepared == prepared) return null;
    _show(questionId, prepared);
    if (_saving[questionId] case final saving?) {
      saving.wanted = prepared;
      return null;
    }
    final saving = _saving[questionId] = _Saving(
      confirmed: current.prepared,
      wanted: prepared,
    );
    try {
      return await _save(questionId, saving);
    } finally {
      _saving.remove(questionId);
    }
  }

  Future<PrepareFailure?> _save(int questionId, _Saving saving) async {
    while (true) {
      final sent = saving.wanted;
      final result = await _repository.setPrepared(questionId, prepared: sent);
      // The session may have ended: send nothing more.
      if (_disposed) return null;
      switch (result) {
        case Ok():
          saving.confirmed = sent;
          _settled[questionId] = sent;
          if (saving.wanted == sent) return null;
        case Error(error: NotFoundException()):
          _settled[questionId] = null;
          _items = [
            for (final note in _items)
              if (note.question.questionId != questionId) note,
          ];
          _notify();
          return const PrepareQuestionGone();
        case Error():
          // After a timeout the server may have applied it anyway, so a
          // newer wish is sent even if it equals the confirmed status.
          if (saving.wanted != sent) continue;
          // Nothing to undo on screen (a reload may have dropped the item).
          if (sent == saving.confirmed || _find(questionId) == null) {
            return null;
          }
          _show(questionId, saving.confirmed);
          return PrepareNotSaved(attempted: sent);
      }
    }
  }

  WeaknessNote? _find(int questionId) => _items
      .where((note) => note.question.questionId == questionId)
      .firstOrNull;

  void _show(int questionId, bool prepared) {
    _items = [
      for (final note in _items)
        note.question.questionId == questionId
            ? note.withPrepared(prepared)
            : note,
    ];
    _notify();
  }

  Future<Result<void>> _load() async {
    Result<List<WeaknessNote>> result;
    do {
      _reloadAgain = false;
      _settled = {};
      result = await _repository.getWeaknessNotes();
    } while (_reloadAgain && !_disposed);
    switch (result) {
      case Ok(:final value):
        _items = [for (final note in value) ?_merged(note)];
        _loaded = true;
        _notify();
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  /// [note] from the server with the changes its answer may have missed;
  /// `null` when the question is gone.
  WeaknessNote? _merged(WeaknessNote note) {
    final id = note.question.questionId;
    if (_saving[id] case final saving?) return note.withPrepared(saving.wanted);
    if (!_settled.containsKey(id)) return note;
    final settled = _settled[id];
    return settled == null ? null : note.withPrepared(settled);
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

/// A running status change of one question.
class _Saving {
  _Saving({required this.confirmed, required this.wanted});

  /// The last status the server is known to have.
  bool confirmed;

  /// The status on screen.
  bool wanted;
}
