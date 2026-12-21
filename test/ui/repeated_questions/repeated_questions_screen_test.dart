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
    viewModel = RepeatedQuestionsViewModel(
      repository: repository,
      clock: () => DateTime(2026, 12, 17),
    );
    addTearDown(viewModel.dispose);
    viewModel.load.execute().ignore();
    final routes = AppRoutes(
      dependencies: testDependencies(repeated: repository),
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

  testWidgets('default: intro, chips, cards in server order', (tester) async {
    await pumpScreen(tester);

    expect(find.text('같은 카테고리에서 2번 이상 받은 질문 · 3개 카테고리'), findsOneWidget);
    for (final label in ['전체', '인성', '직무', '기타']) {
      expect(find.widgetWithText(FilterChip, label), findsOneWidget);
    }
    final cards = tester.widgetList<RepeatedCategoryCard>(
      find.byType(RepeatedCategoryCard),
    );
    expect(cards.map((c) => c.item.categoryId), [7, 11, 9]);
    expect(find.text('4개 회사'), findsOneWidget);
    expect(find.text('질문 5개 · 최근 12.13'), findsOneWidget);
    expect(find.text('질문 4개 · 최근 2025.11.03'), findsOneWidget);
    // Display and label are rounded separately from the raw value.
    expect(find.text('1.8 · 불만족'), findsOneWidget);
    expect(find.text('2.5 · 불만족'), findsOneWidget);
    expect(find.text('3.5 · 만족'), findsOneWidget);
    expect(find.text('1개 회사'), findsOneWidget);
  });

  testWidgets('filter chip refetches with the type', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(FilterChip, '직무'));
    await tester.pumpAndSettle();

    expect(repository.listCalls.last, QuestionType.job);
    expect(find.text('직무 질문 · 2개 카테고리'), findsOneWidget);
    expect(find.byType(RepeatedCategoryCard), findsNWidgets(2));
  });

  testWidgets('filter change keeps cards with a progress bar', (tester) async {
    await pumpScreen(tester);
    final gate = Completer<void>();
    repository.gate = gate;

    await tester.tap(find.widgetWithText(FilterChip, '인성'));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(RepeatedCategoryCard), findsNWidgets(3));

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedCategoryCard), findsOneWidget);
  });

  testWidgets('empty 전체 hides intro and chips', (tester) async {
    repository.repeated = [];
    await pumpScreen(tester);

    expect(find.text('아직 반복된 질문이 없어요'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
    await tester.tap(find.text('지원 내역으로 가기'));
    expect(goToApplications, 1);
  });

  testWidgets('filtered empty offers 전체 보기', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(FilterChip, '기타'));
    await tester.pumpAndSettle();
    expect(find.text('기타 질문 중 반복된 카테고리가 없어요'), findsOneWidget);
    expect(
      find.text('처우·연봉, 역질문 같은 기타 질문을 2번 이상 받으면 여기에 보여요.'),
      findsOneWidget,
    );

    await tester.tap(find.text('전체 보기'));
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedCategoryCard), findsNWidgets(3));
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

    repository.listError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedCategoryCard), findsNWidgets(2));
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
