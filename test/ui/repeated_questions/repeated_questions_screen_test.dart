import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/ui/repeated_question_detail/widgets/repeated_question_detail_screen.dart';
import 'package:interview_loop/ui/repeated_questions/view_models/repeated_questions_view_model.dart';
import 'package:interview_loop/ui/repeated_questions/widgets/repeated_questions_screen.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeRepeatedQuestionRepository repository;
  late RepeatedQuestionsViewModel viewModel;
  late int goToApplications;

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    goToApplications = 0;
    final similar = FakeSimilarQuestionRepository();
    viewModel = RepeatedQuestionsViewModel(
      repository: repository,
      similarRepository: similar,
      clock: () => DateTime(2026, 12, 17),
    );
    addTearDown(viewModel.dispose);
    viewModel.load.execute().ignore();
    final routes = AppRoutes(
      dependencies: testDependencies(repeated: repository, similar: similar),
    );
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => RepeatedQuestionsScreen(
            viewModel: viewModel,
            onOpenCategory: (item) => routes.openRepeatedCategory(
              context,
              categoryId: item.categoryId,
              categoryName: item.categoryName,
              questionType: item.questionType,
            ),
            onOpenGroup: (group) => routes.openSimilarGroup(context, group),
            onGoToApplications: () => goToApplications++,
          ),
        ),
        themeMode: themeMode,
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  setUp(() {
    repository = FakeRepeatedQuestionRepository(
      repeated: [
        testRepeatedCategory(),
        testRepeatedCategory(
          categoryId: 11,
          questionType: QuestionType.job,
          categoryName: '문제 해결 사례',
          questionCount: 4,
          companyCount: 3,
          averageRating: 2.46,
          lastAskedAt: DateTime(2025, 11, 3),
        ),
        testRepeatedCategory(
          categoryId: 9,
          questionType: QuestionType.job,
          categoryName: '경력·프로젝트 경험',
          questionCount: 2,
          companyCount: 1,
          averageRating: 3.5,
        ),
      ],
      byCategory: {
        7: [testCategoryQuestion()],
      },
    );
  });

  testWidgets('default: 2+ companies only, hidden count in the switch', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('회사 2곳 이상에서 받은 질문 · 2개 카테고리'), findsOneWidget);
    for (final label in ['전체', '인성', '직무', '기타']) {
      expect(find.widgetWithText(FilterChip, label), findsOneWidget);
    }
    expect(
      find.widgetWithText(SwitchListTile, '회사 1곳만 나온 것도 보기'),
      findsOneWidget,
    );
    expect(find.text('회사 1곳에서만 나온 카테고리 1개 숨김'), findsOneWidget);
    final cards = tester.widgetList<RepeatedCategoryCard>(
      find.byType(RepeatedCategoryCard),
    );
    expect(cards.map((c) => c.item.categoryId), [7, 11]);
    expect(repository.minCountCalls, [1]);
    expect(find.text('4개 회사'), findsOneWidget);
    expect(find.text('질문 5개 · 최근 12.13'), findsOneWidget);
    expect(find.text('질문 4개 · 최근 2025.11.03'), findsOneWidget);
    // Display and label are rounded separately from the raw value.
    expect(find.text('1.8 · 불만족'), findsOneWidget);
    expect(find.text('2.5 · 불만족'), findsOneWidget);
    expect(find.text('1개 회사'), findsNothing);
    // No section headers with the switch off.
    expect(find.text('회사 2곳 이상에서 나온 카테고리'), findsNothing);
  });

  testWidgets('switch on: sections, neutral badge, no refetch', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();

    expect(repository.listCalls, hasLength(1));
    expect(viewModel.showSingleCompany, isTrue);
    expect(find.text('기록한 질문의 모든 카테고리 · 3개'), findsOneWidget);
    expect(find.text('회사 1곳에서만 나온 카테고리 1개 숨김'), findsNothing);
    expect(find.text('회사 2곳 이상에서 나온 카테고리'), findsOneWidget);
    expect(find.text('회사 1곳에서만 나온 카테고리'), findsOneWidget);
    expect(find.text('2개'), findsOneWidget);
    expect(find.text('1개'), findsOneWidget);
    final cards = tester.widgetList<RepeatedCategoryCard>(
      find.byType(RepeatedCategoryCard),
    );
    expect(cards.map((c) => c.item.categoryId), [7, 11, 9]);
    expect(find.text('1개 회사'), findsOneWidget);
    expect(find.byIcon(Icons.business_outlined), findsOneWidget);
    expect(find.text('3.5 · 만족'), findsOneWidget);

    await tester.tap(find.text('회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedCategoryCard), findsNWidgets(2));
  });

  testWidgets('one question: "내 평가" instead of "내 평가 평균"', (tester) async {
    repository.repeated = [
      testRepeatedCategory(questionCount: 1, companyCount: 2),
    ];
    await pumpScreen(tester);

    expect(find.text('내 평가'), findsOneWidget);
    expect(find.text('내 평가 평균'), findsNothing);
  });

  testWidgets('filter chip refetches with the type', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(FilterChip, '직무'));
    await tester.pumpAndSettle();

    expect(repository.listCalls.last, QuestionType.job);
    expect(repository.minCountCalls.last, 1);
    expect(find.text('직무 질문 · 회사 2곳 이상 · 1개 카테고리'), findsOneWidget);
    expect(find.byType(RepeatedCategoryCard), findsOneWidget);

    await tester.tap(find.text('회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();
    expect(find.text('직무 질문 · 2개 카테고리'), findsOneWidget);
  });

  testWidgets('filter change keeps cards with a progress bar', (tester) async {
    await pumpScreen(tester);
    final gate = Completer<void>();
    repository.gate = gate;

    await tester.tap(find.widgetWithText(FilterChip, '인성'));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(RepeatedCategoryCard), findsNWidgets(2));

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedCategoryCard), findsOneWidget);
  });

  testWidgets('no questions at all hides intro, chips and switch', (
    tester,
  ) async {
    repository.repeated = [];
    await pumpScreen(tester);

    expect(find.text('아직 기록한 질문이 없어요'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
    expect(find.byType(SwitchListTile), findsNothing);
    await tester.tap(find.text('지원 내역으로 가기'));
    expect(goToApplications, 1);
  });

  testWidgets('nothing at 2+ companies: empty state turns the switch on', (
    tester,
  ) async {
    repository.repeated = [
      testRepeatedCategory(companyCount: 1),
      testRepeatedCategory(
        categoryId: 8,
        categoryName: '지원 동기',
        companyCount: 1,
      ),
    ];
    await pumpScreen(tester);

    expect(find.text('아직 여러 회사에서 나온 카테고리가 없어요'), findsOneWidget);
    expect(find.byType(FilterChip), findsNWidgets(4));
    expect(find.text('회사 1곳에서만 나온 카테고리 2개 숨김'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();

    expect(viewModel.showSingleCompany, isTrue);
    expect(find.byType(RepeatedCategoryCard), findsNWidgets(2));
    // Only one group: no section headers.
    expect(find.text('회사 1곳에서만 나온 카테고리'), findsNothing);
  });

  testWidgets('filtered, only one-company items: suggests the switch', (
    tester,
  ) async {
    repository.repeated = [
      testRepeatedCategory(),
      testRepeatedCategory(
        categoryId: 15,
        questionType: QuestionType.etc,
        categoryName: '처우·연봉',
        companyCount: 1,
      ),
    ];
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(FilterChip, '기타'));
    await tester.pumpAndSettle();
    expect(find.text('기타 질문은 아직 여러 회사에서 나오지 않았어요'), findsOneWidget);
    expect(find.text('회사 1곳에서만 나온 기타 질문 카테고리가 1개 있어요.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedCategoryCard), findsOneWidget);
  });

  testWidgets('filtered, nothing recorded: offers 전체 보기', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(FilterChip, '기타'));
    await tester.pumpAndSettle();
    expect(find.text('기타 질문은 아직 기록하지 않았어요'), findsOneWidget);
    expect(find.text('처우·연봉, 역질문 같은 기타 질문을 기록하면 여기에 보여요.'), findsOneWidget);

    await tester.tap(find.text('전체 보기'));
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedCategoryCard), findsNWidgets(2));
  });

  testWidgets('loading: real chips, skeleton cards', (tester) async {
    final gate = Completer<void>();
    repository.gate = gate;
    await pumpScreen(tester, settle: false);

    expect(find.byType(FilterChip), findsNWidgets(4));
    expect(find.bySemanticsLabel('반복 질문을 불러오는 중'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('error keeps chips when a filter is active; retry', (
    tester,
  ) async {
    await pumpScreen(tester);
    repository.listError = const NetworkException();

    await tester.tap(find.widgetWithText(FilterChip, '직무'));
    await tester.pumpAndSettle();
    expect(find.text('반복 질문을 불러오지 못했어요'), findsOneWidget);
    expect(find.byType(FilterChip), findsNWidgets(4));
    expect(find.byType(SwitchListTile), findsNothing);

    repository.listError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedCategoryCard), findsOneWidget);
  });

  testWidgets('card opens 12 with the category title', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(RepeatedCategoryCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(RepeatedQuestionDetailScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, '이직 사유'), findsOneWidget);
  });

  testWidgets('survives 200 % text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);
    await tester.tap(find.text('회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('follows a11y guidelines ($mode)', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(tester, themeMode: mode);
      // Switch on: covers the neutral badge and section headers too.
      viewModel.setShowSingleCompany(true);
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
