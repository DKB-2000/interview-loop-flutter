import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/domain/models/application_query.dart';
import 'package:interview_loop/ui/application_detail/view_models/application_detail_view_model.dart';
import 'package:interview_loop/ui/application_list/view_models/application_list_view_model.dart';
import 'package:interview_loop/ui/application_list/widgets/application_card.dart';
import 'package:interview_loop/ui/application_list/widgets/application_list_screen.dart';
import 'package:interview_loop/utils/result.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository repository;
  late ApplicationListViewModel viewModel;

  void usePhoneSize(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    OpenApplication? onOpen,
    CreateApplication? onCreate,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    usePhoneSize(tester);
    await tester.pumpWidget(
      testApp(
        ApplicationListScreen(
          viewModel: viewModel,
          onOpenApplication: onOpen ?? (_) async => null,
          onCreateApplication: onCreate ?? () async => null,
        ),
        themeMode: themeMode,
      ),
    );
  }

  setUp(() {
    repository = FakeApplicationRepository(
      applications: [
        testApplication(id: 1, deadline: DateTime(2026, 12, 18)),
        testApplication(
          id: 2,
          companyName: '파랑물류테크',
          result: ApplicationResult.rejected,
          stageType: StageType.executiveInterview,
          stageName: null,
          source: ApplicationSource.saramin,
        ),
      ],
    );
    viewModel = ApplicationListViewModel(
      applicationRepository: repository,
      clock: testClock,
    );
  });

  tearDown(() => viewModel.dispose());

  testWidgets('default: cards, count, chips and FAB', (tester) async {
    await viewModel.load();
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationCard), findsNWidgets(2));
    expect(find.text('새벽소프트'), findsOneWidget);
    expect(find.text('총 2건'), findsOneWidget);
    expect(find.text('마감 D-3 · 원티드', findRichText: true), findsOneWidget);
    expect(find.text('실무 면접 · 1차 실무 면접'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, '불합격'), findsOneWidget);
    expect(find.text('단계: 전체'), findsOneWidget);
    expect(find.text('최근 등록순'), findsOneWidget);
    expect(find.text('지원 추가'), findsOneWidget);
    expect(find.text('필터 초기화'), findsNothing);
  });

  testWidgets('loading: skeleton cards, no FAB', (tester) async {
    final gate = Completer<Result<PagedList<Application>>>();
    repository.listHandler = (_, _) => gate.future;
    unawaited(viewModel.load());
    await pumpScreen(tester);
    await tester.pump();

    expect(find.byType(ApplicationCardSkeleton), findsNWidgets(4));
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.bySemanticsLabel('지원 내역을 불러오는 중'), findsOneWidget);

    gate.complete(
      const Result.ok(
        PagedList(items: [], page: 0, totalElements: 0, hasNext: false),
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('empty without filters hides the filter rows', (tester) async {
    repository = FakeApplicationRepository();
    viewModel = ApplicationListViewModel(applicationRepository: repository);
    await viewModel.load();
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text('아직 지원 내역이 없어요'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
    expect(find.text('지원 추가'), findsOneWidget);
  });

  testWidgets('filtered empty names the filter and resets it', (tester) async {
    await viewModel.load();
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, '합격'));
    await tester.pumpAndSettle();

    expect(find.text('조건에 맞는 지원 내역이 없어요'), findsOneWidget);
    expect(find.textContaining('‘합격’ 조건으로'), findsOneWidget);
    expect(repository.listCalls.last.filter.result, ApplicationResult.passed);
    expect(repository.listCalls.last.page, 0);

    await tester.tap(find.widgetWithText(OutlinedButton, '필터 초기화'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationCard), findsNWidgets(2));
    expect(viewModel.filter.isDefault, isTrue);
  });

  testWidgets('stage sheet applies the chosen stage', (tester) async {
    await viewModel.load();
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('단계: 전체'));
    await tester.pumpAndSettle();
    expect(find.text('단계로 필터'), findsOneWidget);

    final option = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('임원 면접'),
    );
    await tester.scrollUntilVisible(
      option,
      100,
      scrollable: find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();

    expect(find.text('단계: 임원 면접'), findsOneWidget);
    expect(find.byType(ApplicationCard), findsOneWidget);
    expect(find.text('필터 초기화'), findsOneWidget);
  });

  testWidgets('error: copy and retry', (tester) async {
    repository.listError = const NetworkException();
    await viewModel.load();
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text('지원 내역을 불러오지 못했어요'), findsOneWidget);
    expect(find.text('인터넷 연결을 확인한 뒤 다시 시도해 주세요.'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    repository.listError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationCard), findsNWidgets(2));
  });

  testWidgets('400: invalid filter copy with reset', (tester) async {
    repository.listError = const ValidationException();
    await viewModel.load();
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text('필터 조건이 올바르지 않아요'), findsOneWidget);
    expect(find.text('필터 초기화'), findsOneWidget);
  });

  testWidgets('next page error shows a footer retry', (tester) async {
    repository = FakeApplicationRepository(
      applications: [
        for (var i = 1; i <= 4; i++)
          testApplication(id: i, companyName: '회사 $i'),
      ],
      pageSize: 2,
    );
    viewModel = ApplicationListViewModel(applicationRepository: repository);
    await viewModel.load();
    repository.listError = const NetworkException();

    // Two cards do not fill the screen, so the next page loads by itself.
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.text('더 불러오지 못했어요'), findsOneWidget);

    repository.listError = null;
    await tester.tap(find.widgetWithText(TextButton, '다시 시도'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationCard), findsNWidgets(4));
    expect(find.text('더 불러오지 못했어요'), findsNothing);
    expect(repository.listCalls.map((c) => c.page), [0, 1, 1]);
  });

  testWidgets('returning with "deleted" shows a SnackBar and refreshes', (
    tester,
  ) async {
    await viewModel.load();
    await pumpScreen(
      tester,
      onOpen: (_) async => ApplicationDetailOutcome.deleted,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('새벽소프트'));
    await tester.pumpAndSettle();

    expect(find.text('지원 내역을 삭제했어요'), findsOneWidget);
    expect(repository.listCalls, hasLength(2));
  });

  testWidgets('large text keeps the card readable', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await viewModel.load();
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('새벽소프트'), findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('follows a11y guidelines ($mode)', (tester) async {
      final handle = tester.ensureSemantics();
      await viewModel.load();
      await pumpScreen(tester, themeMode: mode);
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
