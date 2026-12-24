import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/similar_question.dart';
import 'package:interview_loop/ui/question_detail/view_models/similar_questions_view_model.dart';
import 'package:interview_loop/utils/result.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

const _retryDelay = Duration(milliseconds: 20);

/// Waits past the (shortened) automatic retry and lets it answer.
Future<void> _pastAutoRetry() async {
  await Future<void>.delayed(_retryDelay * 3);
  await pumpEventQueue();
}

void main() {
  late FakeSimilarQuestionRepository repository;

  SimilarQuestionsViewModel create() {
    final viewModel = SimilarQuestionsViewModel(
      repository: repository,
      autoRetryDelay: _retryDelay,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  List<SimilarQuestion> candidates(int count) => [
    for (var i = 0; i < count; i++) testSimilarQuestion(questionId: 100 + i),
  ];

  setUp(() => repository = FakeSimilarQuestionRepository());

  test('the automatic retry waits 5 seconds by default', () {
    expect(
      SimilarQuestionsViewModel.defaultAutoRetryDelay,
      const Duration(seconds: 5),
    );
  });

  test('loading until the response, then ready in server order', () async {
    final gate = Completer<void>();
    repository
      ..gate = gate
      ..byQuestion = {2: readySimilar(candidates(2))};
    final viewModel = create();

    final loading = viewModel.load(2);
    expect(viewModel.status, SimilarSectionStatus.loading);
    gate.complete();
    await loading;

    expect(repository.calls, [2]);
    expect(viewModel.status, SimilarSectionStatus.ready);
    expect(viewModel.items.map((i) => i.questionId), [100, 101]);
    expect(viewModel.hiddenCount, 0);
  });

  test('drops the current question (defensive)', () async {
    repository.byQuestion = {
      2: readySimilar([
        testSimilarQuestion(questionId: 5),
        testSimilarQuestion(questionId: 2),
        testSimilarQuestion(questionId: 6),
      ]),
    };
    final viewModel = create();

    await viewModel.load(2);

    expect(viewModel.items.map((i) => i.questionId), [5, 6]);
  });

  test('more than 3: first 3, then all, then 3 again', () async {
    repository.byQuestion = {2: readySimilar(candidates(5))};
    final viewModel = create();
    await viewModel.load(2);

    expect(viewModel.visibleItems.map((i) => i.questionId), [100, 101, 102]);
    expect(viewModel.hiddenCount, 2);
    expect(viewModel.expanded, isFalse);

    viewModel.toggleExpanded();
    expect(viewModel.expanded, isTrue);
    expect(viewModel.visibleItems, hasLength(5));

    viewModel.toggleExpanded();
    expect(viewModel.visibleItems, hasLength(3));
  });

  test('toggle does nothing with 3 or fewer', () async {
    repository.byQuestion = {2: readySimilar(candidates(3))};
    final viewModel = create();
    await viewModel.load(2);

    viewModel.toggleExpanded();
    expect(viewModel.expanded, isFalse);
    expect(viewModel.hiddenCount, 0);
  });

  test('READY with no items is empty', () async {
    final viewModel = create();

    await viewModel.load(2);

    expect(viewModel.status, SimilarSectionStatus.ready);
    expect(viewModel.items, isEmpty);
  });

  test('404 is empty, not an error', () async {
    repository.error = const NotFoundException();
    final viewModel = create();

    await viewModel.load(2);

    expect(viewModel.status, SimilarSectionStatus.ready);
    expect(viewModel.items, isEmpty);
    await _pastAutoRetry();
    expect(repository.calls, [2]); // No automatic retry.
  });

  test('other failures are an error; 다시 시도 shows loading, refetches', () async {
    repository.error = const NetworkException();
    final viewModel = create();

    await viewModel.load(2);
    expect(viewModel.status, SimilarSectionStatus.error);

    repository
      ..error = null
      ..byQuestion = {2: readySimilar(candidates(1))};
    final retry = viewModel.retry();
    expect(viewModel.status, SimilarSectionStatus.loading);
    await retry;
    expect(viewModel.status, SimilarSectionStatus.ready);
    expect(viewModel.items, hasLength(1));
  });

  test('a bad response is an error too', () async {
    repository.error = const UnexpectedResponseException('bad');
    final viewModel = create();

    await viewModel.load(2);

    expect(viewModel.status, SimilarSectionStatus.error);
  });

  test('PENDING refetches once automatically, then READY', () async {
    repository.responses = [
      const Result.ok(pendingSimilar),
      Result.ok(readySimilar(candidates(2))),
    ];
    final viewModel = create();

    await viewModel.load(2);
    expect(viewModel.status, SimilarSectionStatus.pending);
    expect(repository.calls, [2]);

    await _pastAutoRetry();
    expect(repository.calls, [2, 2]);
    expect(viewModel.status, SimilarSectionStatus.ready);
    expect(viewModel.items, hasLength(2));
  });

  test('still PENDING after the automatic retry: box stays, only one '
      'automatic retry; 다시 확인 keeps the box while checking', () async {
    repository.responses = [const Result.ok(pendingSimilar)];
    final viewModel = create();

    await viewModel.load(2);
    await _pastAutoRetry();
    await _pastAutoRetry();
    expect(repository.calls, [2, 2]);
    expect(viewModel.status, SimilarSectionStatus.pending);

    final gate = Completer<void>();
    repository
      ..gate = gate
      ..responses = [Result.ok(readySimilar(candidates(1)))];
    final check = viewModel.recheck();
    expect(viewModel.checking, isTrue);
    expect(viewModel.status, SimilarSectionStatus.pending);
    viewModel.recheck().ignore(); // Ignored while checking.
    gate.complete();
    await check;

    expect(repository.calls, [2, 2, 2]);
    expect(viewModel.checking, isFalse);
    expect(viewModel.status, SimilarSectionStatus.ready);
  });

  test(
    'a new load (pager) ignores the old answer and cancels its retry',
    () async {
      final gate = Completer<void>();
      repository
        ..gate = gate
        ..byQuestion = {
          1: readySimilar([testSimilarQuestion(questionId: 50)]),
          2: readySimilar([testSimilarQuestion(questionId: 60)]),
        };
      final viewModel = create();

      final first = viewModel.load(1);
      final second = viewModel.load(2);
      gate.complete();
      await Future.wait([first, second]);

      expect(viewModel.items.map((i) => i.questionId), [60]);

      // A pending question's auto retry does not fire after moving on.
      repository
        ..gate = null
        ..byQuestion = {3: pendingSimilar};
      await viewModel.load(3);
      expect(viewModel.status, SimilarSectionStatus.pending);
      await viewModel.load(2);
      await _pastAutoRetry();
      expect(repository.calls, [1, 2, 3, 2]);
    },
  );

  test(
    'load resets expanded; refresh keeps the content until answered',
    () async {
      repository.byQuestion = {2: readySimilar(candidates(5))};
      final viewModel = create();
      await viewModel.load(2);
      viewModel.toggleExpanded();

      final gate = Completer<void>();
      repository.gate = gate;
      final refresh = viewModel.refresh();
      expect(viewModel.status, SimilarSectionStatus.ready);
      expect(viewModel.expanded, isTrue);
      gate.complete();
      await refresh;
      expect(viewModel.expanded, isTrue);

      repository.gate = null;
      await viewModel.load(2);
      expect(viewModel.expanded, isFalse);
    },
  );

  test('dispose cancels the automatic retry', () async {
    repository.responses = [const Result.ok(pendingSimilar)];
    final viewModel = SimilarQuestionsViewModel(
      repository: repository,
      autoRetryDelay: _retryDelay,
    );
    await viewModel.load(2);

    viewModel.dispose();
    await _pastAutoRetry();

    expect(repository.calls, [2]);
  });
}
