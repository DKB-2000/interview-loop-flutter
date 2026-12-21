import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/ui/core/forms/form_outcome.dart';
import 'package:interview_loop/ui/question_form/view_models/question_form_view_model.dart';
import 'package:interview_loop/ui/question_form/widgets/question_form_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeCategoryRepository categories;
  late FakeQuestionRepository questions;
  late QuestionFormViewModel viewModel;
  late Future<FormOutcome<Question>?> popped;

  Future<void> pumpForm(
    WidgetTester tester, {
    Question? initial,
    bool focusAnswer = false,
    bool settle = true,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = QuestionFormViewModel(
      questionRepository: questions,
      categoryRepository: categories,
      interviewId: initial == null ? 5 : null,
      initial: initial,
    );
    addTearDown(viewModel.dispose);
    viewModel.loadCategories.execute().ignore();
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('home')), themeMode: themeMode),
    );
    popped = tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<FormOutcome<Question>>(
            fullscreenDialog: true,
            builder: (_) => QuestionFormScreen(
              viewModel: viewModel,
              interviewContext: testInterviewContext(),
              focusAnswer: focusAnswer,
            ),
          ),
        );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Finder saveButton() => find.widgetWithText(TextButton, '저장');

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  setUp(() {
    categories = FakeCategoryRepository(
      categories: testCategories(custom: [(QuestionType.job, '시스템 설계')]),
    );
    questions = FakeQuestionRepository(
      questions: [testQuestion(id: 3, interviewId: 5, answer: null)],
      categories: categories.categories,
    );
  });

  testWidgets('create: empty, then every required error on 저장', (tester) async {
    await pumpForm(tester);

    expect(find.widgetWithText(AppBar, '질문 추가'), findsOneWidget);
    expect(find.text('새벽소프트 · 2차 면접 · 화상 · 2026.12.10 (목)'), findsOneWidget);
    expect(find.text('대분류를 고르면 세부 카테고리가 나와요.'), findsOneWidget);
    expect(find.text('선택 안 함'), findsNWidgets(2));
    expect(find.text('0 / 500'), findsOneWidget);
    expect(find.text('0 / 3,000'), findsOneWidget);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('확인이 필요한 항목이 3개 있어요.'), findsOneWidget);
    expect(find.text('질문을 입력하세요.'), findsOneWidget);
    expect(find.text('카테고리를 선택하세요.'), findsOneWidget);
    expect(find.text('자기 평가를 선택하세요.'), findsOneWidget);
    expect(questions.saveCalls, isEmpty);
  });

  testWidgets('type → chips with the custom group; switching clears', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('직무 질문'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, '문제 해결 사례'), findsOneWidget);
    expect(find.text('직접 추가한 카테고리'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, '시스템 설계'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, '카테고리 추가'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '전문 지식'));
    await tester.pumpAndSettle();
    expect(find.text('직무 질문 › 전문 지식'), findsOneWidget);

    await tester.tap(find.text('기타 질문'));
    await tester.pumpAndSettle();
    expect(find.text('직접 추가한 카테고리'), findsNothing);
    expect(viewModel.categoryId, isNull);
  });

  testWidgets('add category: created, selected and announced', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.text('기타 질문'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.widgetWithText(ActionChip, '카테고리 추가'));
    expect(find.text('‘기타 질문’ 아래에 새 카테고리를 만들어요.'), findsOneWidget);
    final add = find.widgetWithText(TextButton, '추가');
    expect(tester.widget<TextButton>(add).onPressed, isNull);

    await tester.enterText(
      find.widgetWithText(TextField, '카테고리 이름'),
      ' 코딩 테스트 후기 ',
    );
    await tester.pump();
    await tester.tap(add);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('기타 질문 › 코딩 테스트 후기'), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '코딩 테스트 후기'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('add category: duplicate offers the existing one', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.tap(find.text('직무 질문'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.widgetWithText(ActionChip, '카테고리 추가'));
    await tester.enterText(find.widgetWithText(TextField, '카테고리 이름'), '시스템 설계');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, '추가'));
    await tester.pumpAndSettle();

    expect(find.text('‘시스템 설계’ 카테고리가 이미 있어요.'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '기존 카테고리 선택'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('직무 질문 › 시스템 설계'), findsOneWidget);
    expect(categories.createCalls, isEmpty);
  });

  testWidgets('categories loading shows chip skeletons; error has retry', (
    tester,
  ) async {
    final gate = Completer<void>();
    categories.gate = gate;
    await pumpForm(tester, settle: false);
    await tester.tap(find.text('인성 질문'));
    await tester.pump();
    expect(find.bySemanticsLabel('카테고리를 불러오는 중'), findsOneWidget);

    categories.listError = const NetworkException();
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('카테고리를 불러오지 못했어요'), findsOneWidget);

    categories
      ..gate = null
      ..listError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, '자기소개'), findsOneWidget);
  });

  testWidgets('create: saves and pops with the question', (tester) async {
    await pumpForm(tester);

    await tester.enterText(
      find.widgetWithText(TextField, '질문 *'),
      '1분 자기소개 해 주세요.',
    );
    await tester.tap(find.text('인성 질문'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '자기소개'));
    await tapVisible(tester, find.text('4'));
    expect(find.text('4 · 만족'), findsOneWidget);
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    final outcome = await popped;
    expect(outcome, isA<FormSaved<Question>>());
    final input = questions.saveCalls.single.input;
    expect(input.content, '1분 자기소개 해 주세요.');
    expect(input.answer, '');
    expect(input.rating, 4);
  });

  testWidgets('save network failure keeps the form with a retry SnackBar', (
    tester,
  ) async {
    await pumpForm(tester, initial: questions.questions.single);
    questions.saveError = const NetworkException();

    await tapVisible(tester, find.text('5'));
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('저장하지 못했어요'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, '다시 시도'), findsOneWidget);
    expect(find.widgetWithText(AppBar, '질문 수정'), findsOneWidget);
  });

  testWidgets('404 with a deleted category clears it with an explanation', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(find.widgetWithText(TextField, '질문 *'), '질문');
    await tester.tap(find.text('직무 질문'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '시스템 설계'));
    await tapVisible(tester, find.text('2'));
    final id = viewModel.categoryId!;
    categories.removeElsewhere(id);
    questions.categories = categories.categories;

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('선택한 카테고리가 없어졌어요. 다시 선택해 주세요.'), findsNWidgets(2));
    expect(find.widgetWithText(ChoiceChip, '시스템 설계'), findsNothing);
  });

  testWidgets('404 with the question gone pops as target missing', (
    tester,
  ) async {
    await pumpForm(tester, initial: questions.questions.single);
    questions.saveError = const NotFoundException();

    await tapVisible(tester, find.text('5'));
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(await popped, isA<FormTargetMissing<Question>>());
    expect(find.text('이미 삭제된 질문이에요'), findsOneWidget);
  });

  testWidgets('edit: prefilled; 답변 쓰기 focuses the answer', (tester) async {
    await pumpForm(
      tester,
      initial: questions.questions.single,
      focusAnswer: true,
    );

    expect(find.widgetWithText(AppBar, '질문 수정'), findsOneWidget);
    expect(find.text('직무 질문 › 문제 해결 사례'), findsOneWidget);
    expect(find.text('2 · 불만족'), findsOneWidget);
    final answer = tester.widget<TextField>(
      find.widgetWithText(TextField, '내 답변'),
    );
    expect(answer.focusNode?.hasFocus, isTrue);
    expect(tester.widget<TextButton>(saveButton()).onPressed, isNull);
  });

  testWidgets('discard dialog uses the create copy', (tester) async {
    await pumpForm(tester);
    await tester.enterText(find.widgetWithText(TextField, '질문 *'), '초안');
    await tester.pump();

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();

    expect(find.text('작성한 내용을 버릴까요?'), findsOneWidget);
    expect(find.text('저장하지 않은 내용은 사라져요.'), findsOneWidget);
    await tester.tap(find.text('버리기'));
    await tester.pumpAndSettle();
    expect(await popped, isNull);
  });

  testWidgets('200 % text: short type labels, no overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpForm(tester, initial: questions.questions.single);

    expect(tester.takeException(), isNull);
    expect(find.text('직무'), findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final edit in [false, true]) {
      testWidgets('follows a11y guidelines (edit: $edit, $mode)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpForm(
          tester,
          initial: edit ? questions.questions.single : null,
          themeMode: mode,
        );
        if (!edit) {
          await tester.tap(find.text('직무 질문'));
          await tester.pumpAndSettle();
          await tester.tap(saveButton());
          await tester.pumpAndSettle();
        }

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
