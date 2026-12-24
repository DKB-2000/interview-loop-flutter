import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/ui/repeated_questions/view_models/repeated_questions_view_model.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeRepeatedQuestionRepository repository;
  late FakeSimilarQuestionRepository similar;

  RepeatedQuestionsViewModel create() {
    final viewModel = RepeatedQuestionsViewModel(
      repository: repository,
      similarRepository: similar,
      clock: testClock,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  setUp(() {
    similar = FakeSimilarQuestionRepository(
      groups: [
        testSimilarGroup(),
        testSimilarGroup(groupId: 32, companyCount: 1, questionCount: 2),
        testSimilarGroup(groupId: 33, companyCount: 2),
      ],
    );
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

  group('one-company switch (decisions.md #43-48)', () {
    setUp(() {
      repository.repeated = [
        testRepeatedCategory(),
        testRepeatedCategory(
          categoryId: 9,
          questionType: QuestionType.job,
          categoryName: '경력·프로젝트 경험',
          questionCount: 3,
          companyCount: 1,
        ),
        testRepeatedCategory(
          categoryId: 11,
          questionType: QuestionType.job,
          categoryName: '문제 해결 사례',
          companyCount: 2,
        ),
      ];
    });

    test('always loads minCount=1 and hides one-company items', () async {
      final viewModel = create();

      await viewModel.load.execute();
      await viewModel.selectFilter(QuestionType.job);

      expect(repository.minCountCalls, [1, 1]);
      expect(viewModel.showSingleCompany, isFalse);
      expect(viewModel.visibleItems.map((c) => c.categoryId), [11]);
      expect(viewModel.hiddenCount, 1);
    });

    test('switch shows 2+ companies first, then one-company, without '
        'refetching', () async {
      final viewModel = create();
      await viewModel.load.execute();
      expect(viewModel.visibleItems.map((c) => c.categoryId), [7, 11]);

      viewModel.setShowSingleCompany(true);

      expect(repository.listCalls, hasLength(1));
      expect(viewModel.visibleItems.map((c) => c.categoryId), [7, 11, 9]);
      expect(viewModel.hiddenCount, 0);
      expect(viewModel.multiCompany, hasLength(2));
      expect(viewModel.singleCompany.single.categoryId, 9);
    });

    test('switch value survives a filter change', () async {
      final viewModel = create();
      await viewModel.load.execute();
      viewModel.setShowSingleCompany(true);

      await viewModel.selectFilter(QuestionType.job);

      expect(viewModel.showSingleCompany, isTrue);
      expect(viewModel.visibleItems.map((c) => c.categoryId), [11, 9]);
    });

    test('a new view model starts with the switch off (not persisted)', () {
      final viewModel = create();

      expect(viewModel.showSingleCompany, isFalse);
    });
  });

  group('similar view (handoff 16 B)', () {
    test('defaults to 카테고리별 and does not load groups', () async {
      final viewModel = create();
      await viewModel.load.execute();

      expect(viewModel.view, RepeatedView.category);
      expect(viewModel.groupsStarted, isFalse);
      expect(similar.groupsCalls, 0);
    });

    test('first switch loads groups; later switches use the cache', () async {
      final viewModel = create();
      await viewModel.load.execute();

      viewModel.selectView(RepeatedView.similar);
      expect(viewModel.loadGroups.running, isTrue);
      await pumpEventQueue();

      expect(similar.groupsCalls, 1);
      expect(viewModel.groupsLoaded, isTrue);
      expect(viewModel.groups.map((g) => g.groupId), [31, 32, 33]);

      viewModel
        ..selectView(RepeatedView.category)
        ..selectView(RepeatedView.similar);
      await pumpEventQueue();
      expect(similar.groupsCalls, 1);
      expect(repository.listCalls, hasLength(1));
    });

    test('splits by companyCount with the shared switch', () async {
      final viewModel = create();
      viewModel.selectView(RepeatedView.similar);
      await pumpEventQueue();

      expect(viewModel.multiCompanyGroups.map((g) => g.groupId), [31, 33]);
      expect(viewModel.singleCompanyGroups.map((g) => g.groupId), [32]);
      expect(viewModel.visibleGroups.map((g) => g.groupId), [31, 33]);
      expect(viewModel.hiddenGroupCount, 1);

      viewModel.setShowSingleCompany(true);

      expect(viewModel.visibleGroups.map((g) => g.groupId), [31, 33, 32]);
      expect(viewModel.hiddenGroupCount, 0);
      expect(similar.groupsCalls, 1);
    });

    test('refreshVisible refetches only the visible view', () async {
      final viewModel = create();
      await viewModel.load.execute();
      viewModel.selectView(RepeatedView.similar);
      await pumpEventQueue();

      await viewModel.refreshVisible();
      expect(similar.groupsCalls, 2);
      expect(repository.listCalls, hasLength(1));

      viewModel.selectView(RepeatedView.category);
      await viewModel.refreshVisible();
      expect(similar.groupsCalls, 2);
      expect(repository.listCalls, hasLength(2));
    });

    test('refreshAfterChange refetches groups only once started', () async {
      final viewModel = create();
      await viewModel.load.execute();

      await viewModel.refreshAfterChange();
      expect(similar.groupsCalls, 0);
      expect(repository.listCalls, hasLength(2));

      viewModel.selectView(RepeatedView.similar);
      await pumpEventQueue();
      await viewModel.refreshAfterChange();
      expect(similar.groupsCalls, 2);
      expect(repository.listCalls, hasLength(3));
    });

    test('error keeps the last groups; empty is isGroupsEmpty', () async {
      final viewModel = create();
      viewModel.selectView(RepeatedView.similar);
      await pumpEventQueue();

      similar.groupsError = const NetworkException();
      await viewModel.loadGroups.execute();
      expect(viewModel.loadGroups.error, isTrue);
      expect(viewModel.groups, hasLength(3));

      similar
        ..groupsError = null
        ..groups = [];
      await viewModel.loadGroups.execute();
      expect(viewModel.isGroupsEmpty, isTrue);
    });
  });
}
