import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/domain/models/repeated_question.dart';
import 'package:interview_loop/ui/question_detail/widgets/question_detail_screen.dart';
import 'package:interview_loop/ui/repeated_question_detail/view_models/repeated_question_detail_view_model.dart';
import 'package:interview_loop/ui/repeated_question_detail/widgets/repeated_question_detail_screen.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeRepeatedQuestionRepository repeated;
  late FakeQuestionRepository questions;
  late RepeatedQuestionDetailViewModel viewModel;
  late Future<bool?> popped;

  Future<void> pumpScreen(
    WidgetTester tester, {
    CategorySummary? summary,
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = RepeatedQuestionDetailViewModel(
      categoryId: 7,
      categoryName: '이직 사유',
      questionType: QuestionType.personality,
      repository: repeated,
      initialSummary: summary,
    );
    addTearDown(viewModel.dispose);
    viewModel.load.execute().ignore();
    final routes = AppRoutes(
      dependencies: testDependencies(questions: questions, repeated: repeated),
    );
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('home')), themeMode: themeMode),
    );
    popped = tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<bool>(
            builder: (context) => RepeatedQuestionDetailScreen(
              viewModel: viewModel,
              onOpenQuestion: (item) => routes.openQuestion(
                context,
                questionId: item.questionId,
                interviewContext: testInterviewContext(
                  applicationId: item.applicationId,
                  interviewId: item.interviewId,
                  companyName: item.companyName,
                  round: item.round,
                  format: null,
                ),
                fromCategoryId: 7,
              ),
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

  setUp(() {
    questions = FakeQuestionRepository(
      questions: [
        testQuestion(
          id: 1,
          questionType: QuestionType.personality,
          categoryId: 7,
          categoryName: '이직 사유',
          content: '이직하려는 이유가 무엇인가요?',
        ),
      ],
    );
    repeated = FakeRepeatedQuestionRepository(
      byCategory: {
        7: [
          testCategoryQuestion(questionId: 1, rating: 1),
          testCategoryQuestion(
            questionId: 2,
            applicationId: 5, // Same company, applied again.
            round: 2,
            answer: null,
            rating: 2,
            interviewedAt: DateTime(2026, 12, 1, 10),
          ),
          testCategoryQuestion(
            questionId: 3,
            applicationId: 2,
            companyName: '다솜커머스',
            position: 'Android 개발자',
            rating: 3,
          ),
        ],
      },
    );
  });

  testWidgets('summary recomputed with distinct company names; items', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.widgetWithText(AppBar, '이직 사유'), findsOneWidget);
    expect(find.text('인성 질문 카테고리'), findsOneWidget);
    expect(find.text('2개 회사'), findsOneWidget);
    expect(find.text('질문 3개'), findsOneWidget);
    expect(find.text('2.0 · 불만족'), findsOneWidget);
    expect(find.text('받은 질문 · 최근 면접 순'), findsOneWidget);
    expect(find.byType(CategoryQuestionCard), findsNWidgets(3));
    expect(find.text('2차 면접 · 2026.12.01 (화)'), findsOneWidget);
    expect(find.text('답변을 적지 않았어요'), findsOneWidget);
    expect(find.text('1 · 매우 불만족'), findsOneWidget);
  });

  testWidgets('loading renders the summary from the arguments', (tester) async {
    repeated.gate = Completer<void>();
    await pumpScreen(
      tester,
      settle: false,
      summary: const CategorySummary(
        companyCount: 4,
        questionCount: 5,
        averageRating: AverageRating(1.75),
      ),
    );

    expect(find.text('4개 회사'), findsOneWidget);
    expect(find.text('1.8 · 불만족'), findsOneWidget);
    expect(find.bySemanticsLabel('질문을 불러오는 중'), findsOneWidget);
    repeated.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('2개 회사'), findsOneWidget);
  });

  testWidgets('empty, 404 and error states', (tester) async {
    repeated.byCategory = {7: []};
    await pumpScreen(tester);
    expect(find.text('이 카테고리에 남은 질문이 없어요'), findsOneWidget);
    await tester.tap(find.text('반복 질문 목록으로'));
    await tester.pumpAndSettle();
    expect(await popped, isTrue);

    repeated.byCategory = {};
    await pumpScreen(tester);
    expect(find.text('카테고리를 찾을 수 없어요'), findsOneWidget);

    repeated.detailError = const NetworkException();
    await pumpScreen(tester);
    expect(find.text('질문을 불러오지 못했어요'), findsOneWidget);
  });

  testWidgets('item opens 09 without pager or link card', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(CategoryQuestionCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(QuestionDetailScreen), findsOneWidget);
    expect(find.text('이전 질문'), findsNothing);
    expect(find.textContaining('질문 모아보기'), findsNothing);
  });

  testWidgets('survives 200 % text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);

    expect(tester.takeException(), isNull);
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
