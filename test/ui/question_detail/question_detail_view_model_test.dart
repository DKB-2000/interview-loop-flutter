import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/ui/question_detail/view_models/question_detail_view_model.dart';
import 'package:interview_loop/ui/question_detail/view_models/similar_questions_view_model.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeQuestionRepository questions;
  late FakeRepeatedQuestionRepository repeated;
  late FakeSimilarQuestionRepository similar;

  final sequence = [
    testQuestion(id: 1, rating: 4),
    testQuestion(id: 2),
    testQuestion(id: 3, categoryId: 7, categoryName: '이직 사유'),
  ];

  QuestionDetailViewModel create({
    int questionId = 2,
    bool withSequence = true,
    int? fromCategoryId,
  }) {
    final viewModel = QuestionDetailViewModel(
      questionId: questionId,
      interviewContext: testInterviewContext(),
      questionRepository: questions,
      repeatedQuestionRepository: repeated,
      similarQuestionRepository: similar,
      sequence: withSequence ? sequence : const [],
      fromCategoryId: fromCategoryId,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  setUp(() {
    similar = FakeSimilarQuestionRepository();
    questions = FakeQuestionRepository(questions: sequence);
    repeated = FakeRepeatedQuestionRepository(
      byCategory: {
        11: [
          testCategoryQuestion(questionId: 2), // This company (새벽소프트).
          testCategoryQuestion(questionId: 8, applicationId: 9), // Re-applied.
          testCategoryQuestion(
            questionId: 9,
            applicationId: 2,
            companyName: '다솜커머스',
          ),
          testCategoryQuestion(
            questionId: 10,
            applicationId: 3,
            companyName: '파랑물류테크',
          ),
        ],
        7: [testCategoryQuestion(questionId: 3)],
      },
    );
  });

  test('link count = other distinct company names', () async {
    final viewModel = create();

    await viewModel.start();
    await pumpEventQueue();

    expect(viewModel.question?.id, 2);
    expect(viewModel.position, 2);
    expect(viewModel.total, 3);
    expect(viewModel.linkCount, 2);
  });

  test('link card hidden when the only company is this one, on error, and '
      'from 12 for the same category', () async {
    final third = create(questionId: 3);
    await third.start();
    await pumpEventQueue();
    expect(third.linkCount, isNull); // 0 other companies.

    repeated.detailError = const NetworkException();
    final failing = create();
    await failing.start();
    await pumpEventQueue();
    expect(failing.linkCount, isNull);

    repeated.detailError = null;
    final callsBefore = repeated.detailCalls.length;
    final from12 = create(withSequence: false, fromCategoryId: 11);
    await from12.start();
    await pumpEventQueue();
    expect(from12.linkCount, isNull);
    expect(from12.hasPager, isFalse);
    expect(repeated.detailCalls, hasLength(callsBefore)); // Not fetched.
  });

  test('pager moves in place and refetches the link card', () async {
    final viewModel = create();
    await viewModel.start();
    await pumpEventQueue();

    viewModel.showNext();
    await pumpEventQueue();
    expect(viewModel.question?.id, 3);
    expect(viewModel.hasNext, isFalse);
    expect(viewModel.linkCount, isNull);

    viewModel.showPrevious();
    viewModel.showPrevious();
    await pumpEventQueue();
    expect(viewModel.question?.id, 1);
    expect(viewModel.hasPrevious, isFalse);
  });

  test('404 shows not found and reports changed', () async {
    final viewModel = create(questionId: 42, withSequence: false);

    await viewModel.start();

    expect(viewModel.isNotFound, isTrue);
    expect(viewModel.changed, isTrue);
  });

  test('delete 404 counts as success', () async {
    final viewModel = create();
    await viewModel.start();
    questions.deleteError = const NotFoundException();

    await viewModel.delete.execute();

    expect(viewModel.delete.completed, isTrue);
    expect(viewModel.changed, isTrue);
  });

  test('applyEdited replaces the data and marks changed', () async {
    final viewModel = create();
    await viewModel.start();

    viewModel.applyEdited(testQuestion(id: 2, content: '수정된 질문'));

    expect(viewModel.question?.content, '수정된 질문');
    expect(viewModel.changed, isTrue);
  });

  group('similar section', () {
    test('loads with the preloaded question, in parallel with the link '
        'card', () async {
      final viewModel = create();

      await viewModel.start();
      await pumpEventQueue();

      expect(similar.calls, [2]);
      expect(viewModel.similar.status, SimilarSectionStatus.ready);
    });

    test('without preloaded data: loads after the question; not at all '
        'when it is gone', () async {
      final from12 = create(withSequence: false, fromCategoryId: 11);
      await from12.start();
      await pumpEventQueue();
      expect(similar.calls, [2]);

      final missing = create(questionId: 42, withSequence: false);
      await missing.start();
      await pumpEventQueue();
      expect(similar.calls, [2]);
    });

    test('pager resets the section for the new question', () async {
      similar.byQuestion = {
        2: readySimilar([testSimilarQuestion(questionId: 50)]),
        3: readySimilar([testSimilarQuestion(questionId: 60)]),
      };
      final viewModel = create();
      await viewModel.start();
      await pumpEventQueue();

      viewModel.showNext();
      expect(viewModel.similar.status, SimilarSectionStatus.loading);
      await pumpEventQueue();

      expect(similar.calls, [2, 3]);
      expect(viewModel.similar.items.single.questionId, 60);
    });

    test('a content edit refetches; a rating-only edit does not', () async {
      final viewModel = create();
      await viewModel.start();
      await pumpEventQueue();

      viewModel.applyEdited(testQuestion(id: 2, rating: 5));
      await pumpEventQueue();
      expect(similar.calls, [2]);

      similar.byQuestion = {2: pendingSimilar};
      viewModel.applyEdited(testQuestion(id: 2, content: '수정된 질문'));
      expect(viewModel.similar.status, SimilarSectionStatus.loading);
      await pumpEventQueue();
      expect(similar.calls, [2, 2]);
      expect(viewModel.similar.status, SimilarSectionStatus.pending);
    });

    test('a section failure does not affect the question', () async {
      similar.error = const NetworkException();
      final viewModel = create();

      await viewModel.start();
      await pumpEventQueue();

      expect(viewModel.similar.status, SimilarSectionStatus.error);
      expect(viewModel.question?.id, 2);
      expect(viewModel.load.error, isFalse);
      expect(viewModel.linkCount, 2);
    });

    test('refreshAfterChange refetches the section', () async {
      final viewModel = create();
      await viewModel.start();
      await pumpEventQueue();

      await viewModel.refreshAfterChange();

      expect(similar.calls, [2, 2]);
    });
  });
}
