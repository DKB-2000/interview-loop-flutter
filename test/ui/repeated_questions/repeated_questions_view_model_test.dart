import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/ui/repeated_questions/view_models/repeated_questions_view_model.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeRepeatedQuestionRepository repository;

  RepeatedQuestionsViewModel create() {
    final viewModel = RepeatedQuestionsViewModel(
      repository: repository,
      clock: testClock,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  setUp(() {
    repository = FakeRepeatedQuestionRepository(
      repeated: [
        testRepeatedCategory(),
        testRepeatedCategory(
          categoryId: 11,
          questionType: QuestionType.job,
          categoryName: '문제 해결 사례',
        ),
      ],
    );
  });

  test('loads 전체, then a type filter', () async {
    final viewModel = create();
    expect(viewModel.started, isFalse);

    await viewModel.load.execute();
    expect(viewModel.items, hasLength(2));
    expect(viewModel.shownFilter, isNull);

    await viewModel.selectFilter(QuestionType.job);
    expect(repository.listCalls, [null, QuestionType.job]);
    expect(viewModel.items.single.categoryName, '문제 해결 사례');
    expect(viewModel.shownFilter, QuestionType.job);
  });

  test('a filter picked while loading is fetched afterwards', () async {
    final viewModel = create();
    final gate = Completer<void>();
    repository.gate = gate;

    final first = viewModel.load.execute();
    await viewModel.selectFilter(QuestionType.etc);
    expect(viewModel.filter, QuestionType.etc);
    repository.gate = null;
    gate.complete();
    await first;

    expect(repository.listCalls, [null, QuestionType.etc]);
    expect(viewModel.shownFilter, QuestionType.etc);
    expect(viewModel.items, isEmpty);
    expect(viewModel.isEmptyAll, isFalse);
  });

  test('empty 전체 is the "nothing repeated" state', () async {
    repository.repeated = [];
    final viewModel = create();

    await viewModel.load.execute();

    expect(viewModel.isEmptyAll, isTrue);
  });

  test('retry after 400 resets the filter to 전체', () async {
    final viewModel = create();
    repository.listError = const ValidationException();
    await viewModel.selectFilter(QuestionType.job);
    expect(viewModel.load.error, isTrue);

    repository.listError = null;
    await viewModel.retry();

    expect(viewModel.filter, isNull);
    expect(viewModel.items, hasLength(2));
  });
}
