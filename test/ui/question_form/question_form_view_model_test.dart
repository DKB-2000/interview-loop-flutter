import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/category.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/ui/core/forms/form_view_model.dart';
import 'package:interview_loop/ui/question_form/view_models/question_form_view_model.dart';
import 'package:interview_loop/utils/result.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeCategoryRepository categories;
  late FakeQuestionRepository questions;

  QuestionFormViewModel create({Question? initial}) {
    final viewModel = QuestionFormViewModel(
      questionRepository: questions,
      categoryRepository: categories,
      interviewId: initial == null ? 5 : null,
      initial: initial,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  Category category(String name) =>
      categories.categories.firstWhere((c) => c.name == name);

  setUp(() {
    categories = FakeCategoryRepository(
      categories: testCategories(custom: [(QuestionType.job, '시스템 설계')]),
    );
    questions = FakeQuestionRepository(
      questions: [testQuestion(id: 3, interviewId: 5)],
      categories: categories.categories,
    );
  });

  test('categories group by type: built-in first, then custom', () async {
    final viewModel = create();
    await viewModel.loadCategories.execute();

    final job = viewModel.categoriesOf(QuestionType.job);
    expect(job.builtIn.map((c) => c.name).first, '직무 이해');
    expect(job.builtIn, hasLength(6));
    expect(job.custom.map((c) => c.name), ['시스템 설계']);
    expect(viewModel.categoriesOf(QuestionType.etc).custom, isEmpty);
  });

  test('create: required fields, then save with trimmed values', () async {
    final viewModel = create();
    await viewModel.loadCategories.execute();
    expect(viewModel.isDirty, isFalse);

    await viewModel.save.execute();
    expect(viewModel.issueFor(QuestionField.content), isA<RequiredIssue>());
    expect(viewModel.issueFor(QuestionField.category), isA<RequiredIssue>());
    expect(viewModel.issueFor(QuestionField.rating), isA<RequiredIssue>());
    expect(viewModel.issueFor(QuestionField.answer), isNull);
    expect(viewModel.issueCount, 3);

    viewModel
      ..content = '  협업 중 갈등은?  '
      ..selectCategory(category('협업·갈등'))
      ..rating = 3;
    await viewModel.save.execute();

    expect(viewModel.save.completed, isTrue);
    final call = questions.saveCalls.single;
    expect(call.interviewId, 5);
    expect(call.input.content, '협업 중 갈등은?');
    expect(call.input.categoryId, category('협업·갈등').id);
    expect(
      (viewModel.save.result as Ok<Question>).value.questionType,
      QuestionType.personality,
    );
  });

  test('switching type clears a category of another type', () async {
    final viewModel = create();
    await viewModel.loadCategories.execute();
    viewModel.selectCategory(category('전문 지식'));

    viewModel.selectType(QuestionType.job);
    expect(viewModel.categoryId, category('전문 지식').id);

    viewModel.selectType(QuestionType.etc);
    expect(viewModel.categoryId, isNull);
    expect(viewModel.type, QuestionType.etc);
  });

  test('edit: prefilled, dirty only after a change, PUT', () async {
    final viewModel = create(initial: questions.questions.single);
    expect(viewModel.type, QuestionType.job);
    expect(viewModel.selectedCategoryName, '문제 해결 사례'); // Before load.
    expect(viewModel.canSave, isFalse);

    viewModel.rating = 4;
    expect(viewModel.canSave, isTrue);
    await viewModel.save.execute();

    expect(questions.saveCalls.single.questionId, 3);
    expect(questions.questions.single.rating, 4);
  });

  test('answer over 3000 is invalid; server 400 maps to fields', () async {
    final viewModel = create(initial: questions.questions.single);
    viewModel.answer = 'a' * 3001;
    await viewModel.save.execute();
    expect(viewModel.issueFor(QuestionField.answer), isA<TooLongIssue>());

    viewModel.answer = 'ok';
    questions.saveError = const ValidationException(
      fieldErrors: {'categoryId': '카테고리를 선택하세요.', 'foo': '기타 오류'},
    );
    await viewModel.save.execute();
    expect(
      viewModel.issueFor(QuestionField.category),
      isA<ServerIssue>().having((i) => i.message, 'message', '카테고리를 선택하세요.'),
    );
    expect(viewModel.unmappedServerMessages, ['기타 오류']);
  });

  group('add category', () {
    test('creates, appends to the custom group and selects it', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      viewModel.selectType(QuestionType.etc);

      await viewModel.addCategory.execute('  코딩 테스트 후기 ');

      final outcome = (viewModel.addCategory.result as Ok).value;
      expect(outcome, isA<CategoryAdded>());
      expect(categories.createCalls.single.type, QuestionType.etc);
      expect(
        viewModel.categoriesOf(QuestionType.etc).custom.single.name,
        '코딩 테스트 후기',
      );
      expect(viewModel.selectedCategoryName, '코딩 테스트 후기');
    });

    test(
      'client duplicate check (same type, trimmed) skips the request',
      () async {
        final viewModel = create();
        await viewModel.loadCategories.execute();
        viewModel.selectType(QuestionType.job);

        await viewModel.addCategory.execute(' 시스템 설계 ');

        final outcome = (viewModel.addCategory.result as Ok).value;
        expect(
          outcome,
          isA<CategoryDuplicate>().having(
            (d) => d.existing?.name,
            'existing',
            '시스템 설계',
          ),
        );
        expect(categories.createCalls, isEmpty);
      },
    );

    test('409 (created elsewhere) reloads and reports the duplicate', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      viewModel.selectType(QuestionType.etc);
      categories.addElsewhere(
        const Category(
          id: 99,
          type: QuestionType.etc,
          name: '복지',
          builtIn: false,
        ),
      );

      await viewModel.addCategory.execute('복지');

      final outcome = (viewModel.addCategory.result as Ok).value;
      expect(
        outcome,
        isA<CategoryDuplicate>().having((d) => d.existing?.id, 'id', 99),
      );
      expect(categories.listCalls, 2);
      expect(viewModel.categoriesOf(QuestionType.etc).custom, hasLength(1));
    });
  });

  group('404 on save', () {
    test('category deleted: selection cleared with an explanation', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      viewModel
        ..content = '질문'
        ..selectCategory(category('시스템 설계'))
        ..rating = 2;
      final id = category('시스템 설계').id;
      categories.removeElsewhere(id);
      questions.categories = categories.categories;

      await viewModel.save.execute();
      expect(viewModel.submitError, FormSubmitError.notFound);

      expect(await viewModel.explainNotFound(), NotFoundCause.category);
      expect(viewModel.categoryId, isNull);
      expect(
        viewModel.issueFor(QuestionField.category),
        isA<MissingReferenceIssue>(),
      );

      viewModel.selectCategory(category('전문 지식'));
      expect(viewModel.issueFor(QuestionField.category), isNull);
    });

    test('question deleted: the target is missing', () async {
      final viewModel = create(initial: questions.questions.single);
      await viewModel.loadCategories.execute();
      viewModel.rating = 5;
      questions.saveError = const NotFoundException();

      await viewModel.save.execute();

      expect(await viewModel.explainNotFound(), NotFoundCause.target);
      expect(viewModel.categoryId, 11);
    });

    test('categories unavailable: unknown', () async {
      final viewModel = create(initial: questions.questions.single);
      categories.listError = const NetworkException();

      expect(await viewModel.explainNotFound(), NotFoundCause.unknown);
    });
  });

  group('manage categories (decisions.md #38-42)', () {
    test('rename replaces the item; the selection summary follows', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      viewModel.selectCategory(category('시스템 설계'));
      final dirtyBefore = viewModel.isDirty;

      final result = await viewModel.renameCategory(
        category('시스템 설계'),
        '  분산 시스템 설계 ',
      );

      expect(result, isA<Ok<RenameCategoryOutcome>>());
      expect(categories.renameCalls.single.name, '분산 시스템 설계');
      expect(viewModel.selectedCategoryName, '분산 시스템 설계');
      expect(
        viewModel.categoriesOf(QuestionType.job).custom.single.name,
        '분산 시스템 설계',
      );
      expect(viewModel.isDirty, dirtyBefore);
    });

    test(
      'client duplicate check includes built-ins of the same type',
      () async {
        final viewModel = create();
        await viewModel.loadCategories.execute();
        final custom = category('시스템 설계');

        expect(
          viewModel.findDuplicate(
            QuestionType.job,
            ' 전문 지식 ',
            excludeId: custom.id,
          ),
          isNotNull,
        );
        expect(
          viewModel.findDuplicate(
            QuestionType.etc,
            '전문 지식',
            excludeId: custom.id,
          ),
          isNull,
        );
        expect(
          viewModel.findDuplicate(
            QuestionType.job,
            '시스템 설계',
            excludeId: custom.id,
          ),
          isNull,
        );
      },
    );

    test(
      'rename 409 after a same-name category appeared → duplicate',
      () async {
        final viewModel = create();
        await viewModel.loadCategories.execute();
        categories.addElsewhere(
          const Category(
            id: 40,
            type: QuestionType.job,
            name: '코드 리뷰',
            builtIn: false,
          ),
        );

        final result = await viewModel.renameCategory(
          category('시스템 설계'),
          '코드 리뷰',
        );

        expect((result as Ok).value, isA<RenameDuplicate>());
        expect(viewModel.categoriesOf(QuestionType.job).custom, hasLength(2));
      },
    );

    test('rename 409 for another reason → refused', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      categories.renameError = const ConflictException();

      final result = await viewModel.renameCategory(category('시스템 설계'), '새 이름');

      expect((result as Ok).value, isA<RenameRefused>());
    });

    test('rename 404 reloads and clears a selection that is gone', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      final custom = category('시스템 설계');
      viewModel.selectCategory(custom);
      categories.removeElsewhere(custom.id);

      final result = await viewModel.renameCategory(custom, '새 이름');

      expect((result as Ok).value, isA<RenameTargetGone>());
      expect(viewModel.categoryId, isNull);
      expect(viewModel.categoriesOf(QuestionType.job).custom, isEmpty);
    });

    test('rename network failure is an error result', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      categories.renameError = const NetworkException();

      final result = await viewModel.renameCategory(category('시스템 설계'), '새 이름');

      expect(result, isA<Error<RenameCategoryOutcome>>());
      expect(viewModel.isCategoryBusy(category('시스템 설계').id), isFalse);
    });

    test('delete removes it and clears the selection', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      final custom = category('시스템 설계');
      viewModel.selectCategory(custom);

      final result = await viewModel.deleteCategory(custom);

      final outcome = (result as Ok).value as CategoryDeleted;
      expect(outcome.selectionCleared, isTrue);
      expect(viewModel.categoryId, isNull);
      expect(viewModel.categoriesOf(QuestionType.job).custom, isEmpty);
    });

    test('delete 409 on a user category means "in use"', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      final custom = category('시스템 설계');
      categories.inUse = {custom.id};

      final result = await viewModel.deleteCategory(custom);

      expect((result as Ok).value, isA<CategoryInUse>());
      expect(viewModel.categoriesOf(QuestionType.job).custom, hasLength(1));
    });

    test('delete 404 removes the row as if deleted', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      final custom = category('시스템 설계');
      categories.removeElsewhere(custom.id);

      final result = await viewModel.deleteCategory(custom);

      expect((result as Ok).value, isA<CategoryAlreadyGone>());
      expect(viewModel.categoriesOf(QuestionType.job).custom, isEmpty);
    });

    test('delete failure keeps the row; busy only while running', () async {
      final viewModel = create();
      await viewModel.loadCategories.execute();
      final custom = category('시스템 설계');
      categories.deleteError = const NetworkException();

      final future = viewModel.deleteCategory(custom);
      expect(viewModel.isCategoryBusy(custom.id), isTrue);
      final result = await future;

      expect(result, isA<Error<DeleteCategoryOutcome>>());
      expect(viewModel.isCategoryBusy(custom.id), isFalse);
      expect(viewModel.categoriesOf(QuestionType.job).custom, hasLength(1));
    });
  });
}
