import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/domain/models/similar_group.dart';
import 'package:interview_loop/ui/repeated_questions/view_models/repeated_questions_view_model.dart';
import 'package:interview_loop/ui/repeated_questions/widgets/repeated_questions_screen.dart';
import 'package:interview_loop/ui/repeated_questions/widgets/similar_group_card.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:interview_loop/ui/similar_group_detail/widgets/similar_group_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

// Screen 11's "비슷한 질문" view (handoff 16 B). The category view is
// covered by repeated_questions_screen_test.dart.
void main() {
  late FakeRepeatedQuestionRepository repository;
  late FakeSimilarQuestionRepository similar;
  late RepeatedQuestionsViewModel viewModel;

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = RepeatedQuestionsViewModel(
      repository: repository,
      similarRepository: similar,
      clock: () => DateTime(2026, 12, 20),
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
            onGoToApplications: () {},
          ),
        ),
        themeMode: themeMode,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> switchToSimilar(WidgetTester tester) async {
    await tester.tap(find.text('비슷한 질문'));
    await tester.pumpAndSettle();
  }

  List<int> cardIds(WidgetTester tester) => tester
      .widgetList<SimilarGroupCard>(find.byType(SimilarGroupCard))
      .map((c) => c.group.groupId)
      .toList();

  setUp(() {
    repository = FakeRepeatedQuestionRepository(
      repeated: [testRepeatedCategory()],
    );
    similar = FakeSimilarQuestionRepository(
      groups: [
        testSimilarGroup(
          groupId: 41,
          representativeContent: '1분 동안 자기소개 해 주세요',
          categories: const [
            GroupCategory(
              questionType: QuestionType.personality,
              categoryName: '자기소개',
            ),
          ],
          companyCount: 5,
          averageRating: 3.4,
          lastAskedAt: DateTime(2026, 12, 14),
        ),
        testSimilarGroup(),
        testSimilarGroup(
          groupId: 51,
          representativeContent: '협업하며 갈등을 겪은 경험이 있나요?',
          companyCount: 1,
          questionCount: 2,
          averageRating: 4,
        ),
      ],
    );
  });

  testWidgets('카테고리별 is the default; groups load on the first switch', (
    tester,
  ) async {
    await pumpScreen(tester);

    final segments = tester.widget<SegmentedButton<RepeatedView>>(
      find.byType(SegmentedButton<RepeatedView>),
    );
    expect(segments.selected, {RepeatedView.category});
    expect(segments.showSelectedIcon, isTrue);
    expect(find.text('회사 2곳 이상에서 받은 질문 · 1개 카테고리'), findsOneWidget);
    expect(similar.groupsCalls, 0);

    await switchToSimilar(tester);

    expect(similar.groupsCalls, 1);
    expect(find.text('회사 2곳 이상에서 받은 비슷한 질문 · 2개 묶음'), findsOneWidget);
    expect(
      find.text('문장이 비슷한 질문끼리 묶은 후보예요. 다른 질문이 섞여 있을 수 있어요.'),
      findsOneWidget,
    );
    expect(find.text('회사 1곳에서만 나온 묶음 1개 숨김'), findsOneWidget);
    // No type chips in this view.
    expect(find.byType(FilterChip), findsNothing);
    expect(cardIds(tester), [41, 31]);
  });

  testWidgets('group card: category summary, title, stats, rating', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToSimilar(tester);

    expect(find.text('인성 질문 › 자기소개'), findsOneWidget);
    expect(find.text('직무 질문 › 문제 해결 사례 외 1개'), findsOneWidget);
    expect(find.text('1분 동안 자기소개 해 주세요'), findsOneWidget);
    expect(find.text('5개 회사'), findsOneWidget);
    expect(find.text('질문 5개 · 최근 12.14'), findsOneWidget);
    expect(find.text('질문 5개 · 최근 12.18'), findsOneWidget);
    expect(find.text('3.4 · 보통'), findsOneWidget);
    expect(find.text('2.6 · 보통'), findsOneWidget);
    expect(find.text('내 평가 평균'), findsNWidgets(2));
    // Never a similarity score.
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('점수'), findsNothing);
  });

  testWidgets('card semantics read as a candidate', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);
    await switchToSimilar(tester);

    expect(
      find.bySemanticsLabel(
        RegExp(
          '^비슷한 질문 묶음 후보\\. 직무 질문 › 문제 해결 사례 외 1개\\. '
          '트래픽이 갑자기 몰리면 어떻게 대응하나요\\?\\. '
          '4개 회사에서 질문 5개\\. 내 평가 평균 2\\.6점, 보통\\. 최근 ',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('switch on: sections and one-company groups, no refetch', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToSimilar(tester);

    await tester.tap(find.text('회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();

    expect(similar.groupsCalls, 1);
    expect(find.text('기록한 질문의 비슷한 질문 묶음 · 3개'), findsOneWidget);
    expect(find.text('회사 2곳 이상에서 나온 묶음'), findsOneWidget);
    expect(find.text('회사 1곳에서만 나온 묶음'), findsOneWidget);
    expect(find.text('1개 회사'), findsOneWidget);
    expect(cardIds(tester), [41, 31, 51]);

    // The same flag drives the category view.
    await tester.tap(find.text('카테고리별'));
    await tester.pumpAndSettle();
    expect(viewModel.showSingleCompany, isTrue);
    expect(find.text('기록한 질문의 모든 카테고리 · 1개'), findsOneWidget);
  });

  testWidgets('loading: skeletons; segments stay interactive', (tester) async {
    await pumpScreen(tester);
    final gate = Completer<void>();
    similar.groupsGate = gate;

    await tester.tap(find.text('비슷한 질문'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.bySemanticsLabel('비슷한 질문 묶음을 불러오는 중'), findsOneWidget);
    expect(find.byType(SimilarGroupCard), findsNothing);

    await tester.tap(find.text('카테고리별'));
    await tester.pump();
    expect(find.text('회사 2곳 이상에서 받은 질문 · 1개 카테고리'), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    await switchToSimilar(tester);
    expect(cardIds(tester), [41, 31]);
    expect(similar.groupsCalls, 1);
  });

  testWidgets('no groups (frame 6): tonal button switches back', (
    tester,
  ) async {
    similar.groups = [];
    await pumpScreen(tester);
    await switchToSimilar(tester);

    expect(find.text('아직 비슷한 질문 묶음이 없어요'), findsOneWidget);
    expect(find.textContaining('방금 기록한 질문은 반영되기까지'), findsOneWidget);
    expect(find.text('회사 1곳만 나온 것도 보기'), findsNothing);

    await tester.tap(find.text('카테고리별로 보기'));
    await tester.pumpAndSettle();
    expect(viewModel.view, RepeatedView.category);
    expect(find.text('회사 2곳 이상에서 받은 질문 · 1개 카테고리'), findsOneWidget);
  });

  testWidgets('only one-company groups: suggests the switch', (tester) async {
    similar.groups = [testSimilarGroup(groupId: 51, companyCount: 1)];
    await pumpScreen(tester);
    await switchToSimilar(tester);

    expect(find.text('아직 여러 회사에서 나온 묶음이 없어요'), findsOneWidget);
    expect(find.text('회사 1곳에서만 나온 묶음 1개 숨김'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();
    expect(cardIds(tester), [51]);
  });

  testWidgets('error block with retry', (tester) async {
    similar.groupsError = const NetworkException();
    await pumpScreen(tester);
    await switchToSimilar(tester);

    expect(find.text('반복 질문을 불러오지 못했어요'), findsOneWidget);
    expect(find.byType(SegmentedButton<RepeatedView>), findsOneWidget);

    similar.groupsError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(cardIds(tester), [41, 31]);
  });

  testWidgets('no questions at all: segments hidden', (tester) async {
    repository.repeated = [];
    await pumpScreen(tester);

    expect(find.text('아직 기록한 질문이 없어요'), findsOneWidget);
    expect(find.byType(SegmentedButton<RepeatedView>), findsNothing);
  });

  testWidgets('pull-to-refresh refetches the visible view only', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToSimilar(tester);

    await tester.fling(
      find.byType(SimilarGroupCard).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(similar.groupsCalls, 2);
    expect(repository.listCalls, hasLength(1));
  });

  testWidgets('card opens the group detail; a 404 back refetches', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToSimilar(tester);

    await tester.tap(find.byType(SimilarGroupCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(SimilarGroupDetailScreen), findsOneWidget);
    expect(similar.groupDetailCalls, [41]);
    // The fake has no detail for 41: the stale-group state.
    expect(find.text('묶음을 찾을 수 없어요'), findsOneWidget);

    await tester.tap(find.text('반복 질문 목록으로'));
    await tester.pumpAndSettle();
    expect(find.byType(SimilarGroupDetailScreen), findsNothing);
    expect(similar.groupsCalls, 2);
    expect(repository.listCalls, hasLength(2));
  });

  testWidgets('survives 200 % text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);
    await switchToSimilar(tester);
    await tester.tap(find.text('회사 1곳만 나온 것도 보기'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('follows a11y guidelines ($mode)', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(tester, themeMode: mode);
      await switchToSimilar(tester);
      viewModel.setShowSingleCompany(true);
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
