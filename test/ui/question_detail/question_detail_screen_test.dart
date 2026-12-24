import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/interview.dart';
import 'package:interview_loop/domain/models/similar_question.dart';
import 'package:interview_loop/ui/question_detail/view_models/question_detail_view_model.dart';
import 'package:interview_loop/ui/question_detail/widgets/question_detail_screen.dart';
import 'package:interview_loop/ui/question_detail/widgets/similar_questions_section.dart';
import 'package:interview_loop/ui/repeated_question_detail/widgets/repeated_question_detail_screen.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:interview_loop/utils/result.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeQuestionRepository questions;
  late FakeRepeatedQuestionRepository repeated;
  late FakeSimilarQuestionRepository similar;
  late QuestionDetailViewModel viewModel;
  late Future<bool?> popped;

  final sequence = [
    testQuestion(id: 1, rating: 4),
    testQuestion(id: 2),
    testQuestion(id: 3, answer: null, rating: 3),
  ];

  AppRoutes routes() => AppRoutes(
    dependencies: testDependencies(
      questions: questions,
      repeated: repeated,
      similar: similar,
    ),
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
      similarQuestionRepository: similar,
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
              onOpenSimilar: (item) =>
                  routes().openSimilarQuestion(context, item),
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  setUp(() {
    similar = FakeSimilarQuestionRepository();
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

  group('비슷한 질문 후보', () {
    List<SimilarQuestion> fiveCandidates() => [
      testSimilarQuestion(),
      testSimilarQuestion(
        questionId: 22,
        companyName: '온결모빌리티',
        content: '갑자기 사용자가 급증했을 때 DB 부하를 어떻게 줄이시겠어요?',
        categoryName: '전문 지식',
        rating: 2,
        interviewedAt: DateTime(2026, 12, 1, 10),
      ),
      testSimilarQuestion(
        questionId: 23,
        companyName: '솔빛게임즈',
        round: 2,
        content: '이벤트 오픈 때 동시 접속자가 몰리면 어떤 순서로 확인하세요?',
        rating: 4,
        interviewedAt: DateTime(2026, 11, 27, 10),
      ),
      testSimilarQuestion(questionId: 24, companyName: '네번째회사'),
      testSimilarQuestion(questionId: 25, companyName: '다섯번째회사'),
    ];

    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('default: header, count, caption, 3 cards, more / less', (
      tester,
    ) async {
      similar.byQuestion = {2: readySimilar(fiveCandidates())};
      await pumpScreen(tester);
      await scrollTo(tester, find.text('후보 2개 더 보기'));

      expect(find.text('비슷한 질문 후보'), findsOneWidget);
      expect(find.text('5개'), findsOneWidget);
      expect(find.text('문장이 비슷한 다른 질문이에요. 같은 질문이 아닐 수도 있어요.'), findsOneWidget);
      expect(find.byType(SimilarQuestionCard), findsNWidgets(3));
      expect(find.text('파랑물류테크 · 1차 면접 · 2026.12.18 (금)'), findsOneWidget);
      expect(find.text('3 · 보통'), findsOneWidget);
      expect(find.text('직무 질문 › 전문 지식'), findsOneWidget);
      expect(find.text('네번째회사 · 1차 면접 · 2026.12.18 (금)'), findsNothing);
      expect(find.textContaining('%'), findsNothing); // Never a score.
      expect(
        find.bySemanticsLabel(
          '비슷한 질문 후보. 파랑물류테크, 1차 면접, 2026년 12월 18일. '
          '주문이 몰리는 시간대에 서버가 버티지 못하면 어떻게 하실 건가요?. '
          '직무 질문, 문제 해결 사례. 자기 평가 3점, 보통.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('후보 2개 더 보기'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('접기'));
      expect(find.byType(SimilarQuestionCard), findsNWidgets(5));
      expect(find.byIcon(Icons.expand_less), findsOneWidget);

      await tester.tap(find.text('접기'));
      await tester.pumpAndSettle();
      expect(find.byType(SimilarQuestionCard), findsNWidgets(3));
      expect(find.text('후보 2개 더 보기'), findsOneWidget);
    });

    testWidgets('3 or fewer: no more button', (tester) async {
      similar.byQuestion = {2: readySimilar(fiveCandidates().take(2).toList())};
      await pumpScreen(tester);
      await scrollTo(tester, find.text('2개'));

      expect(find.byType(SimilarQuestionCard), findsNWidgets(2));
      expect(find.textContaining('더 보기'), findsNothing);
    });

    testWidgets('loading: skeleton while the question is already shown', (
      tester,
    ) async {
      final gate = Completer<void>();
      similar.gate = gate;
      await pumpScreen(tester);

      expect(find.text('장애를 해결한 경험을 말해 주세요.'), findsOneWidget);
      await scrollTo(tester, find.text('비슷한 질문 후보'));
      expect(find.bySemanticsLabel('비슷한 질문 후보를 불러오는 중'), findsOneWidget);
      expect(find.textContaining('문장이 비슷한'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('아직 비슷한 질문 후보가 없어요'), findsOneWidget);
    });

    testWidgets('READY with none: empty box, no count, no caption', (
      tester,
    ) async {
      await pumpScreen(tester);
      await scrollTo(tester, find.text('아직 비슷한 질문 후보가 없어요'));

      expect(find.text('다른 면접에서 문장이 비슷한 질문을 기록하면 여기에 보여요.'), findsOneWidget);
      expect(find.text('다시 확인'), findsNothing);
      expect(find.textContaining('문장이 비슷한 다른'), findsNothing);
      expect(find.textContaining('개'), findsNothing);
    });

    testWidgets('404 is the empty box', (tester) async {
      similar.error = const NotFoundException();
      await pumpScreen(tester);
      await scrollTo(tester, find.text('아직 비슷한 질문 후보가 없어요'));

      expect(find.text('후보를 불러오지 못했어요'), findsNothing);
    });

    testWidgets('error: inline box, 09 and the link card stay; retry', (
      tester,
    ) async {
      similar.error = const NetworkException();
      await pumpScreen(tester);

      expect(find.text('장애를 해결한 경험을 말해 주세요.'), findsOneWidget);
      expect(find.text('‘문제 해결 사례’ 질문 모아보기'), findsOneWidget);
      await scrollTo(tester, find.text('후보를 불러오지 못했어요'));
      expect(find.text('질문 기록은 그대로 있어요.'), findsOneWidget);

      similar
        ..error = null
        ..byQuestion = {
          2: readySimilar([testSimilarQuestion()]),
        };
      await tester.tap(find.widgetWithText(TextButton, '다시 시도'));
      await tester.pumpAndSettle();

      expect(find.byType(SimilarQuestionCard), findsOneWidget);
      expect(find.text('1개'), findsOneWidget);
    });

    testWidgets('PENDING: 찾고 있어요, one automatic refetch after 5 s', (
      tester,
    ) async {
      similar.responses = [
        const Result.ok(pendingSimilar),
        Result.ok(readySimilar([testSimilarQuestion()])),
      ];
      await pumpScreen(tester);
      await scrollTo(tester, find.text('비슷한 질문을 찾고 있어요'));
      expect(find.text('방금 저장한 질문은 후보가 나오기까지 잠시 걸릴 수 있어요.'), findsOneWidget);
      expect(find.text('다시 확인'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      expect(similar.calls, [2]);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(similar.calls, [2, 2]);
      expect(find.byType(SimilarQuestionCard), findsOneWidget);
      expect(find.text('비슷한 질문을 찾고 있어요'), findsNothing);
    });

    testWidgets('still PENDING: box and 다시 확인 stay; 다시 확인 refetches', (
      tester,
    ) async {
      similar.responses = [const Result.ok(pendingSimilar)];
      await pumpScreen(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 10));
      expect(similar.calls, [2, 2]);

      await scrollTo(tester, find.text('다시 확인'));
      expect(find.text('비슷한 질문을 찾고 있어요'), findsOneWidget);

      similar.responses = [const Result.ok(SimilarQuestions.none())];
      await tester.tap(find.text('다시 확인'));
      await tester.pumpAndSettle();
      expect(similar.calls, [2, 2, 2]);
      expect(find.text('아직 비슷한 질문 후보가 없어요'), findsOneWidget);
    });

    testWidgets('candidate tap opens 09 for it without a pager', (
      tester,
    ) async {
      questions = FakeQuestionRepository(
        questions: [
          ...sequence,
          testQuestion(
            id: 21,
            interviewId: 4,
            content: '주문이 몰리는 시간대에 서버가 버티지 못하면 어떻게 하실 건가요?',
            rating: 3,
          ),
        ],
      );
      similar.byQuestion = {
        2: readySimilar([testSimilarQuestion()]),
      };
      await pumpScreen(tester);
      await scrollTo(tester, find.byType(SimilarQuestionCard));

      await tester.tap(find.byType(SimilarQuestionCard));
      await tester.pumpAndSettle();

      expect(find.byType(QuestionDetailScreen), findsOneWidget);
      expect(find.text('파랑물류테크 · 1차 면접 · 2026.12.18 (금)'), findsOneWidget);
      expect(find.text('이전 질문'), findsNothing);
      expect(questions.getCalls.last, 21);
      expect(similar.calls.last, 21);
    });

    testWidgets('survives 200 % text with candidates', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      similar.byQuestion = {2: readySimilar(fiveCandidates())};
      await pumpScreen(tester);
      await scrollTo(tester, find.text('후보 2개 더 보기'));

      expect(tester.takeException(), isNull);
      expect(find.byType(SimilarQuestionCard), findsNWidgets(3));
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('candidates and error box follow a11y guidelines ($mode)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        similar.byQuestion = {2: readySimilar(fiveCandidates())};
        await pumpScreen(tester, themeMode: mode);
        await scrollTo(tester, find.text('후보 2개 더 보기'));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        similar.error = const NetworkException();
        await tester.pumpWidget(const SizedBox());
        await pumpScreen(tester, themeMode: mode);
        await scrollTo(tester, find.text('후보를 불러오지 못했어요'));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });
}
