import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/domain/models/repeated_question.dart';
import 'package:interview_loop/ui/repeated_question_detail/view_models/repeated_question_detail_view_model.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeRepeatedQuestionRepository repository;

  RepeatedQuestionDetailViewModel create({CategorySummary? summary}) {
    final viewModel = RepeatedQuestionDetailViewModel(
      categoryId: 7,
      categoryName: '이직 사유',
      questionType: QuestionType.personality,
      repository: repository,
      initialSummary: summary,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  setUp(() {
    repository = FakeRepeatedQuestionRepository(
      byCategory: {
        7: [
          testCategoryQuestion(questionId: 1, rating: 1),
          testCategoryQuestion(questionId: 2, applicationId: 5, rating: 2),
          testCategoryQuestion(
            questionId: 3,
            applicationId: 2,
            companyName: '다솜커머스',
            rating: 3,
          ),
        ],
      },
    );
  });

  test('summary starts from the arguments, then is recomputed', () async {
    final viewModel = create(
      summary: const CategorySummary(
        companyCount: 9,
        questionCount: 9,
        averageRating: AverageRating(5),
      ),
    );
    expect(viewModel.summary?.companyCount, 9);

    await viewModel.load.execute();

    expect(viewModel.summary?.companyCount, 2); // Distinct names.
    expect(viewModel.summary?.questionCount, 3);
    expect(viewModel.summary?.averageRating.display, '2.0');
    expect(viewModel.questions.map((q) => q.questionId), [1, 2, 3]);
  });

  test('404 and empty states', () async {
    repository.byCategory = {7: []};
    final empty = create();
    await empty.load.execute();
    expect(empty.loaded, isTrue);
    expect(empty.questions, isEmpty);
    expect(empty.summary, isNull);

    repository.byCategory = {};
    final missing = create();
    await missing.load.execute();
    expect(missing.isNotFound, isTrue);

    repository.detailError = const NetworkException();
    final failing = create();
    await failing.load.execute();
    expect(failing.isNotFound, isFalse);
    expect(failing.load.error, isTrue);
  });

  test('a change in 09 refetches and is reported', () async {
    final viewModel = create();
    await viewModel.load.execute();

    await viewModel.refreshAfterChange();

    expect(repository.detailCalls, [7, 7]);
    expect(viewModel.changed, isTrue);
  });
}
