import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/interview.dart';
import 'package:interview_loop/ui/question_detail/view_models/question_detail_view_model.dart';
import 'package:interview_loop/ui/question_detail/widgets/question_detail_screen.dart';
import 'package:interview_loop/ui/repeated_question_detail/widgets/repeated_question_detail_screen.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeQuestionRepository questions;
  late FakeRepeatedQuestionRepository repeated;
  late QuestionDetailViewModel viewModel;
  late Future<bool?> popped;

  final sequence = [
    testQuestion(id: 1, rating: 4),
    testQuestion(id: 2),
    testQuestion(id: 3, answer: null, rating: 3),
  ];

  AppRoutes routes() => AppRoutes(
    dependencies: testDependencies(questions: questions, repeated: repeated),
  );

  Future<void> pumpScreen(
    WidgetTester tester, {
    int questionId = 2,
    bool fromInterview = true,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = QuestionDetailViewModel(
      questionId: questionId,
      interviewContext: testInterviewContext(
        format: fromInterview ? InterviewFormat.video : null,
      ),
      questionRepository: questions,
      repeatedQuestionRepository: repeated,
      sequence: fromInterview ? sequence : const [],
      fromCategoryId: fromInterview ? null : 11,
    );
    addTearDown(viewModel.dispose);
    await viewModel.start();
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('home')), themeMode: themeMode),
    );
    popped = tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<bool>(
            builder: (context) => QuestionDetailScreen(
              viewModel: viewModel,
              onEditQuestion: (question, ctx, {required focusAnswer}) =>
                  routes().openQuestionForm(
                    context,
                    interviewContext: ctx,
                    question: question,
                    focusAnswer: focusAnswer,
                  ),
              onOpenCategory: (question) => routes().openRepeatedCategory(
                context,
                categoryId: question.categoryId,
                categoryName: question.categoryName,
                questionType: question.questionType,
              ),
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  setUp(() {
    questions = FakeQuestionRepository(questions: sequence);
    repeated = FakeRepeatedQuestionRepository(
      byCategory: {
        11: [
          testCategoryQuestion(questionId: 2),
          testCategoryQuestion(
            questionId: 9,
            applicationId: 2,
            companyName: '다솜커머스',
          ),
        ],
      },
    );
  });

  testWidgets('from 07: context, chip, rating, answer, link card, pager', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('질문 기록'), findsOneWidget);
    expect(find.text('새벽소프트 · 2차 면접 · 화상 · 2026.12.10 (목)'), findsOneWidget);
    expect(find.text('장애를 해결한 경험을 말해 주세요.'), findsOneWidget);
    expect(find.text('직무 질문 › 문제 해결 사례'), findsOneWidget);
    expect(find.text('2 · 불만족'), findsOneWidget);
    expect(find.text('‘문제 해결 사례’ 질문 모아보기'), findsOneWidget);
    expect(find.text('다른 회사 1곳에서도 이 카테고리 질문을 받았어요'), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.bySemanticsLabel('카테고리: 직무 질문, 문제 해결 사례'), findsOneWidget);
  });

  testWidgets('pager replaces the content in place', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('다음 질문'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('아직 답변을 적지 않았어요'), findsOneWidget);
    expect(find.text('답변 쓰기'), findsOneWidget);
    final next = tester.widget<TextButton>(
      find.ancestor(
        of: find.text('다음 질문'),
        matching: find.byWidgetPredicate((w) => w is TextButton),
      ),
    );
    expect(next.onPressed, isNull);

    // Back stays the same route.
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isTrue);
  });

  testWidgets('from 12: no pager, no format, no link card', (tester) async {
    await pumpScreen(tester, fromInterview: false);

    expect(find.text('새벽소프트 · 2차 면접 · 2026.12.10 (목)'), findsOneWidget);
    expect(find.text('이전 질문'), findsNothing);
    expect(find.textContaining('질문 모아보기'), findsNothing);
  });

  testWidgets('link card opens 12', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('‘문제 해결 사례’ 질문 모아보기'));
    await tester.pumpAndSettle();

    expect(find.byType(RepeatedQuestionDetailScreen), findsOneWidget);
    expect(find.text('직무 질문 카테고리'), findsOneWidget);
  });

  testWidgets('edit via 10 updates the view and reports changed', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('질문 수정'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '질문 수정'), findsOneWidget);
    await tester.ensureVisible(find.text('5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.text('5 · 매우 만족'), findsOneWidget);
    expect(find.text('저장했어요'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(await popped, isTrue);
  });

  testWidgets('delete asks, then pops changed with a SnackBar', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    expect(find.text('이 질문을 삭제할까요?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();

    expect(await popped, isTrue);
    expect(find.text('질문을 삭제했어요'), findsOneWidget);
    expect(questions.questions.map((q) => q.id), [1, 3]);
  });

  testWidgets('error and 404 states', (tester) async {
    questions.getError = const NetworkException();
    await pumpScreen(tester, fromInterview: false);
    expect(find.text('질문을 불러오지 못했어요'), findsOneWidget);

    questions.getError = null;
    questions = FakeQuestionRepository();
    await tester.pumpWidget(const SizedBox());
    await pumpScreen(tester, fromInterview: false);
    expect(find.text('질문을 찾을 수 없어요'), findsOneWidget);
  });

  testWidgets('survives 200 % text (icon-only pager)', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);

    expect(tester.takeException(), isNull);
    expect(find.byTooltip('다음 질문'), findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('follows a11y guidelines ($mode)', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(tester, themeMode: mode);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
