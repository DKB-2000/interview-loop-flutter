import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/ui/interview_detail/view_models/interview_detail_view_model.dart';
import 'package:interview_loop/ui/interview_detail/widgets/interview_detail_screen.dart';
import 'package:interview_loop/ui/interview_detail/widgets/question_card.dart';
import 'package:interview_loop/ui/question_detail/widgets/question_detail_screen.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository applications;
  late FakeInterviewRepository interviews;
  late FakeQuestionRepository questions;
  late FakeCategoryRepository categories;
  late InterviewDetailViewModel viewModel;
  late Future<InterviewDetailOutcome?> popped;

  AppRoutes routes() => AppRoutes(
    dependencies: testDependencies(
      applications: applications,
      interviews: interviews,
      questions: questions,
      categories: categories,
    ),
  );

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = InterviewDetailViewModel(
      applicationId: 1,
      interviewId: 5,
      interviewRepository: interviews,
      questionRepository: questions,
      applicationRepository: applications,
      companyName: '새벽소프트',
      position: '백엔드 개발자',
    );
    addTearDown(viewModel.dispose);
    await viewModel.loadAll();
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('home')), themeMode: themeMode),
    );
    popped = tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<InterviewDetailOutcome>(
            builder: (context) => InterviewDetailScreen(
              viewModel: viewModel,
              onEditInterview: (interview, {required focusReview}) =>
                  routes().openInterviewForm(
                    context,
                    applicationId: 1,
                    interview: interview,
                    focusReview: focusReview,
                  ),
              onAddQuestion: (interviewContext) => routes().openQuestionForm(
                context,
                interviewContext: interviewContext,
              ),
              onOpenQuestion: (question, sequence, interviewContext) =>
                  routes().openQuestion(
                    context,
                    questionId: question.id,
                    interviewContext: interviewContext,
                    sequence: sequence,
                    preloaded: question,
                  ),
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  setUp(() {
    applications = FakeApplicationRepository(applications: [testApplication()]);
    interviews = FakeInterviewRepository(
      interviews: [
        testInterview(
          id: 5,
          round: 2,
          interviewedAt: DateTime(2026, 12, 13, 14, 30),
          review: '라이브 코딩 위주였다.',
        ),
      ],
    );
    categories = FakeCategoryRepository();
    questions = FakeQuestionRepository(
      questions: [
        testQuestion(id: 1, interviewId: 5, rating: 4),
        testQuestion(
          id: 2,
          interviewId: 5,
          questionType: QuestionType.personality,
          categoryId: 7,
          categoryName: '이직 사유',
          content: '이직하려는 이유는?',
          answer: null,
          rating: 1,
        ),
      ],
    );
  });

  testWidgets('default: header, review, questions in input order', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('새벽소프트 · 백엔드 개발자'), findsOneWidget);
    expect(find.text('2차 면접'), findsOneWidget);
    expect(find.text('화상 · 2026.12.13 (일) 14:30'), findsOneWidget);
    expect(find.text('라이브 코딩 위주였다.'), findsOneWidget);
    expect(find.text('더 보기'), findsNothing); // Short review.
    expect(find.text('받은 질문 2', findRichText: true), findsOneWidget);
    final cards = tester.widgetList<QuestionCard>(find.byType(QuestionCard));
    expect(cards.map((c) => c.question.id), [1, 2]);
    expect(find.text('직무 질문 › 문제 해결 사례'), findsOneWidget);
    expect(find.text('4 · 만족'), findsOneWidget);
    expect(find.text('1 · 매우 불만족'), findsOneWidget);
    expect(find.text('답변 없음'), findsOneWidget);
    expect(find.text('질문 추가'), findsOneWidget);
  });

  testWidgets('empty review and no questions', (tester) async {
    interviews = FakeInterviewRepository(
      interviews: [testInterview(id: 5, review: null)],
    );
    questions = FakeQuestionRepository();
    await pumpScreen(tester);

    expect(find.text('아직 후기를 적지 않았어요'), findsOneWidget);
    expect(find.text('후기 쓰기'), findsOneWidget);
    expect(find.text('아직 기록한 질문이 없어요'), findsOneWidget);
    expect(find.text('받은 질문', findRichText: true), findsOneWidget);
  });

  testWidgets('long review collapses to 6 lines with 더 보기 / 접기', (
    tester,
  ) async {
    interviews = FakeInterviewRepository(
      interviews: [
        testInterview(
          id: 5,
          review: List.generate(12, (i) => '${i + 1}번째 줄').join('\n'),
        ),
      ],
    );
    await pumpScreen(tester);

    expect(find.text('더 보기'), findsOneWidget);
    await tester.tap(find.text('더 보기'));
    await tester.pumpAndSettle();
    expect(find.text('접기'), findsOneWidget);
  });

  testWidgets('questions-only error is inline; retry recovers', (tester) async {
    questions.listError = const NetworkException();
    await pumpScreen(tester);

    expect(find.text('질문을 불러오지 못했어요'), findsOneWidget);
    expect(find.text('2차 면접'), findsOneWidget);
    expect(find.text('질문 추가'), findsOneWidget);

    questions.listError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestionCard), findsNWidgets(2));
  });

  testWidgets('404 shows the not-found state', (tester) async {
    interviews = FakeInterviewRepository();
    await pumpScreen(tester);

    expect(find.text('면접 기록을 찾을 수 없어요'), findsOneWidget);
    await tester.tap(find.text('돌아가기'));
    await tester.pumpAndSettle();
    expect(await popped, InterviewDetailOutcome.changed);
  });

  testWidgets('network error before the first load offers retry', (
    tester,
  ) async {
    interviews.getError = const NetworkException();
    await pumpScreen(tester);

    expect(find.text('면접 기록을 불러오지 못했어요'), findsOneWidget);
    interviews.getError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('2차 면접'), findsOneWidget);
  });

  testWidgets('delete dialog mentions the questions; failure offers retry', (
    tester,
  ) async {
    await pumpScreen(tester);
    interviews.deleteError = const NetworkException();

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    expect(
      find.text('‘새벽소프트’ 2차 면접 기록과 받은 질문 2개가 함께 삭제되며, 되돌릴 수 없어요.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();
    expect(find.text('삭제하지 못했어요'), findsOneWidget);

    interviews.deleteError = null;
    await tester.tap(find.widgetWithText(SnackBarAction, '다시 시도'));
    await tester.pumpAndSettle();
    expect(await popped, InterviewDetailOutcome.deleted);
  });

  testWidgets('edit icon opens 08; saving updates the header', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('면접 수정'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '면접 기록 수정'), findsOneWidget);
    await tester.tap(find.text('전화'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.text('전화 · 2026.12.13 (일) 14:30'), findsOneWidget);
    expect(find.text('면접 기록을 수정했어요'), findsOneWidget);
  });

  testWidgets('question card opens 09 with the pager', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(QuestionCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(QuestionDetailScreen), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
  });

  testWidgets('FAB opens 10; a saved question is appended', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('질문 추가'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '질문 추가'), findsOneWidget);
    expect(find.text('새벽소프트 · 2차 면접 · 화상 · 2026.12.13 (일)'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, '질문 *'),
      '팀에서 갈등이 있었던 경험은?',
    );
    await tester.tap(find.text('인성 질문'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '협업·갈등'));
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.byType(InterviewDetailScreen), findsOneWidget);
    expect(find.text('질문을 저장했어요'), findsOneWidget);
    expect(find.text('받은 질문 3', findRichText: true), findsOneWidget);
    expect(find.text('인성 질문 › 협업·갈등'), findsOneWidget);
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
