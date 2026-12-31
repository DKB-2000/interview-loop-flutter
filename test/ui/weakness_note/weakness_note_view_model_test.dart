import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/ui/weakness_note/view_models/weakness_note_view_model.dart';
import 'package:interview_loop/utils/result.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

const _ok = Result<void>.ok(null);
const _offline = Result<void>.error(NetworkException());
const _gone = Result<void>.error(NotFoundException());

void main() {
  late FakeWeaknessNoteRepository repository;
  late WeaknessNoteViewModel viewModel;

  List<int> ids() =>
      viewModel.visibleItems.map((n) => n.question.questionId).toList();

  /// Holds each status change until its completer is completed, in order.
  List<Completer<Result<void>>> holdSaves() {
    final saves = <Completer<Result<void>>>[];
    repository.prepareHandler = (_, _) {
      saves.add(Completer());
      return saves.last.future;
    };
    return saves;
  }

  setUp(() async {
    repository = FakeWeaknessNoteRepository(notes: testWeaknessNotes());
    viewModel = WeaknessNoteViewModel(repository: repository);
    await viewModel.refresh();
  });

  test('counts and segments', () {
    expect(
      (viewModel.total, viewModel.doneCount, viewModel.todoCount),
      (6, 2, 4),
    );
    expect(viewModel.filter, PrepFilter.todo);
    expect(ids(), [1, 2, 3, 4]);
    viewModel.selectFilter(PrepFilter.done);
    expect(ids(), [5, 6]);
    viewModel.selectFilter(PrepFilter.all);
    expect(ids(), hasLength(6));
  });

  test('sort orders with their ties', () {
    viewModel.selectFilter(PrepFilter.all);
    // Companies 4, 3, 2, then 1: rating 1 first, then the most recent.
    expect(ids(), [1, 2, 5, 3, 4, 6]);
    viewModel.selectSort(WeaknessSort.lowestRating);
    // 1 and 2 have the same date: the higher id first.
    expect(ids(), [5, 3, 2, 1, 4, 6]);
    viewModel.selectSort(WeaknessSort.mostRecent);
    expect(ids(), [2, 1, 5, 4, 3, 6]);
  });

  test('a toggle shows at once and is saved', () async {
    final saves = holdSaves();
    final done = viewModel.setPrepared(1, prepared: true);
    expect(ids(), [2, 3, 4]);
    expect(viewModel.doneCount, 3);
    saves.single.complete(_ok);
    expect(await done, isNull);
    expect(repository.prepareCalls, [(1, true)]);
    expect(ids(), [2, 3, 4]);
  });

  test('a failure restores the item', () async {
    repository.prepareError = const ServerException(statusCode: 500);
    final failure = await viewModel.setPrepared(1, prepared: true);
    expect((failure! as PrepareNotSaved).attempted, isTrue);
    expect(ids(), [1, 2, 3, 4]);
  });

  test('404 removes the item', () async {
    repository.prepareHandler = (_, _) async => _gone;
    expect(
      await viewModel.setPrepared(1, prepared: true),
      isA<PrepareQuestionGone>(),
    );
    expect(ids(), [2, 3, 4]);
    expect(viewModel.total, 5);
  });

  test('an unchanged status or an unknown item sends nothing', () async {
    await viewModel.setPrepared(1, prepared: false);
    await viewModel.setPrepared(99, prepared: true);
    expect(repository.prepareCalls, isEmpty);
  });

  group('rapid taps', () {
    test('on one item: one request at a time, the last state wins', () async {
      final saves = holdSaves();
      final first = viewModel.setPrepared(1, prepared: true);
      expect(await viewModel.setPrepared(1, prepared: false), isNull);
      expect(repository.prepareCalls, [(1, true)]);
      expect(ids(), contains(1));

      saves[0].complete(_ok);
      await pumpEventQueue();
      expect(repository.prepareCalls, [(1, true), (1, false)]);
      saves[1].complete(_ok);
      expect(await first, isNull);
      expect(ids(), contains(1));
      expect(repository.notes.where((n) => n.prepared), hasLength(2));
    });

    test('three taps end where the first one did: no extra request', () async {
      final saves = holdSaves();
      final first = viewModel.setPrepared(1, prepared: true);
      await viewModel.setPrepared(1, prepared: false);
      await viewModel.setPrepared(1, prepared: true);
      saves.single.complete(_ok);
      expect(await first, isNull);
      expect(repository.prepareCalls, hasLength(1));
      expect(ids(), isNot(contains(1)));
    });

    test('the second save fails: back to what the first one saved', () async {
      final saves = holdSaves();
      final first = viewModel.setPrepared(1, prepared: true);
      await viewModel.setPrepared(1, prepared: false);
      saves[0].complete(_ok);
      await pumpEventQueue();
      saves[1].complete(_offline);
      expect((await first)! as PrepareNotSaved, isA<PrepareNotSaved>());
      expect(ids(), isNot(contains(1)));
    });

    test('the first save fails (maybe applied): the undo is still sent, and '
        'there is nothing to report', () async {
      final saves = holdSaves();
      final first = viewModel.setPrepared(1, prepared: true);
      await viewModel.setPrepared(1, prepared: false);
      saves[0].complete(_offline);
      await pumpEventQueue();
      expect(repository.prepareCalls.last, (1, false));
      saves[1].complete(_offline);
      expect(await first, isNull);
      expect(ids(), contains(1));
    });

    test('on different items: independent requests and outcomes', () async {
      final saves = holdSaves();
      final one = viewModel.setPrepared(1, prepared: true);
      final two = viewModel.setPrepared(2, prepared: true);
      expect(repository.prepareCalls, [(1, true), (2, true)]);
      saves[1].complete(_ok);
      saves[0].complete(_offline);
      expect(await one, isA<PrepareNotSaved>());
      expect(await two, isNull);
      expect(ids(), [1, 3, 4]);
    });
  });

  group('reload during a change', () {
    test('an older answer does not bring back the old status', () async {
      repository.listGate = Completer();
      final reload = viewModel.refresh();
      await viewModel.setPrepared(1, prepared: true); // Saved meanwhile.
      final saves = holdSaves();
      final two = viewModel.setPrepared(2, prepared: true); // Still running.
      repository.listGate!.complete();
      await reload;
      expect(ids(), [3, 4]);

      saves.single.complete(_offline);
      expect(await two, isA<PrepareNotSaved>());
      expect(ids(), [2, 3, 4]);
    });

    test('an older answer does not bring back a deleted question', () async {
      repository.listGate = Completer();
      final reload = viewModel.refresh();
      repository.prepareHandler = (_, _) async => _gone;
      await viewModel.setPrepared(1, prepared: true);
      repository.listGate!.complete();
      await reload;
      expect(ids(), [2, 3, 4]);
    });

    test('a failed change of an item that left the list is silent', () async {
      final saves = holdSaves();
      final one = viewModel.setPrepared(1, prepared: true);
      repository.notes = repository.notes.sublist(3);
      await viewModel.refresh();
      saves.single.complete(_offline);
      expect(await one, isNull);
      expect(viewModel.total, 3);
    });

    test('the server list wins for everything else', () async {
      await viewModel.setPrepared(1, prepared: true);
      repository.notes = [testWeaknessNote()]; // Changed on another device.
      await viewModel.refresh();
      expect(ids(), [1]);
    });
  });

  test('refresh during a request fetches again and waits for it', () async {
    repository.listGate = Completer();
    final first = viewModel.refresh();
    final second = viewModel.refresh();
    repository.notes = [testWeaknessNote(questionId: 9)];
    repository.listGate!.complete();
    await Future.wait([first, second]);
    expect(repository.listCalls, 3); // setUp's and these two.
    expect(ids(), [9]);
  });

  test('error, then retry', () async {
    repository.listError = const NetworkException();
    await viewModel.refresh();
    expect(viewModel.load.error, isTrue);
    repository.listError = null;
    await viewModel.refresh();
    expect(viewModel.load.error, isFalse);
    expect(viewModel.total, 6);
  });

  test('after dispose nothing more is sent', () async {
    final saves = holdSaves();
    final first = viewModel.setPrepared(1, prepared: true);
    await viewModel.setPrepared(1, prepared: false);
    viewModel.dispose();
    saves.single.complete(_ok);
    expect(await first, isNull);
    expect(repository.prepareCalls, hasLength(1));
  });
}
