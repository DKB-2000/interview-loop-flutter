import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/domain/models/interview.dart';
import 'package:interview_loop/ui/application_detail/view_models/application_detail_view_model.dart';
import 'package:interview_loop/ui/application_detail/widgets/application_detail_screen.dart';
import 'package:interview_loop/ui/application_detail/widgets/interview_section.dart';
import 'package:interview_loop/ui/core/forms/form_widgets.dart';
import 'package:interview_loop/ui/interview_detail/widgets/interview_detail_screen.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository applications;
  late FakeInterviewRepository interviews;
  late ApplicationDetailViewModel viewModel;
  late Future<ApplicationDetailOutcome?> popped;

  // Real form routes over the same fakes, so edit / add flows run end to end.
  AppRoutes routes() => AppRoutes(
    dependencies: testDependencies(
      applications: applications,
      interviews: interviews,
    ),
  );

  Future<void> pumpScreen(
    WidgetTester tester, {
    int id = 1,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = ApplicationDetailViewModel(
      applicationId: id,
      applicationRepository: applications,
      interviewRepository: interviews,
      clock: testClock,
    );
    addTearDown(viewModel.dispose);
    await viewModel.loadAll();
    // Push over a placeholder home, as the shell does, so the screen can pop.
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('home')), themeMode: themeMode),
    );
    popped = tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<ApplicationDetailOutcome>(
            builder: (context) => ApplicationDetailScreen(
              viewModel: viewModel,
              onEditApplication: (application) =>
                  routes().editApplication(context, application),
              onCreateInterview: ({required existingInterviews}) =>
                  routes().createInterview(
                    context,
                    applicationId: id,
                    existingInterviews: existingInterviews,
                    companyName: viewModel.application?.companyName,
                    position: viewModel.application?.position,
                  ),
              onOpenInterview: (interview) => routes().openInterview(
                context,
                applicationId: id,
                interviewId: interview.id,
                companyName: viewModel.application?.companyName,
                position: viewModel.application?.position,
                preloaded: interview,
              ),
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  setUp(() {
    applications = FakeApplicationRepository(
      applications: [
        testApplication(id: 1, deadline: DateTime(2026, 12, 15)),
        testApplication(
          id: 2,
          companyName: '파랑물류테크',
          result: ApplicationResult.rejected,
        ),
      ],
    );
    interviews = FakeInterviewRepository(
      interviews: [
        testInterview(id: 1, round: 1, interviewedAt: DateTime(2026, 12, 3)),
        testInterview(
          id: 2,
          round: 2,
          format: InterviewFormat.onsite,
          interviewedAt: DateTime(2026, 12, 13, 14),
        ),
      ],
    );
  });

  testWidgets('in progress: header, status, info and interviews', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('새벽소프트'), findsOneWidget);
    expect(find.text('원티드'), findsOneWidget);
    expect(find.text('공고 보기'), findsOneWidget);
    expect(find.text('2026.12.15 (오늘)'), findsOneWidget);
    expect(find.text('2026.12.02'), findsOneWidget);
    expect(find.text('면접 기록 2', findRichText: true), findsOneWidget);
    final cards = tester.widgetList<InterviewCard>(find.byType(InterviewCard));
    expect(cards.map((c) => c.interview.round), [2, 1]);
    expect(find.text('2026.12.13 (일) 14:00'), findsOneWidget);
    final stageButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '단계 변경'),
    );
    expect(stageButton.onPressed, isNotNull);
    expect(find.textContaining('결과가 확정되어'), findsNothing);
    expect(find.text('면접 추가'), findsOneWidget);
  });

  testWidgets('final result: summary, locked stage and notice', (tester) async {
    await pumpScreen(tester, id: 2);

    expect(find.text('실무 면접에서 불합격'), findsOneWidget);
    final stageButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '단계 변경'),
    );
    expect(stageButton.onPressed, isNull);
    expect(find.textContaining('결과가 확정되어 단계를 바꿀 수 없어요'), findsOneWidget);
  });

  testWidgets('empty interviews and interview error are inline', (
    tester,
  ) async {
    interviews = FakeInterviewRepository();
    await pumpScreen(tester);
    expect(find.text('아직 면접 기록이 없어요'), findsOneWidget);

    interviews.error = const NetworkException();
    await viewModel.loadInterviews.execute();
    await tester.pumpAndSettle();
    // Already loaded once: the empty card stays rather than flashing an error.
    expect(find.text('아직 면접 기록이 없어요'), findsOneWidget);
  });

  testWidgets('interview error before the first load offers retry', (
    tester,
  ) async {
    interviews.error = const NetworkException();
    await pumpScreen(tester);

    expect(find.text('면접 기록을 불러오지 못했어요'), findsOneWidget);
    expect(find.text('새벽소프트'), findsOneWidget);

    interviews.error = null;
    await tester.tap(find.widgetWithText(TextButton, '다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(InterviewCard), findsNWidgets(2));
  });

  testWidgets('404 shows the not-found state', (tester) async {
    await pumpScreen(tester, id: 99);

    expect(find.text('지원 내역을 찾을 수 없어요'), findsOneWidget);

    await tester.tap(find.text('목록으로 돌아가기'));
    await tester.pumpAndSettle();
    expect(await popped, ApplicationDetailOutcome.changed);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('network error shows retry', (tester) async {
    applications.getError = const NetworkException();
    await pumpScreen(tester);

    expect(find.text('지원 내역을 불러오지 못했어요'), findsOneWidget);
    applications.getError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('새벽소프트'), findsOneWidget);
  });

  testWidgets('result change saves and confirms', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(TextButton, '결과 변경'));
    await tester.pumpAndSettle();
    expect(find.textContaining('현재 단계 ‘실무 면접’'), findsOneWidget);
    final save = find.widgetWithText(FilledButton, '저장');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.tap(find.text('합격').last);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('결과를 ‘합격’(으)로 바꿨어요'), findsOneWidget);
    expect(find.text('실무 면접에서 합격'), findsOneWidget);
    expect(viewModel.outcome, ApplicationDetailOutcome.changed);

    // System back pops with the outcome so the list refreshes.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(await popped, ApplicationDetailOutcome.changed);
  });

  testWidgets('result change network failure keeps the sheet open', (
    tester,
  ) async {
    await pumpScreen(tester);
    applications.changeResultError = const NetworkException();

    await tester.tap(find.widgetWithText(TextButton, '결과 변경'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('지원 철회').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.text('저장하지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
    expect(find.text('결과 변경'), findsNWidgets(2)); // Button + sheet title.
  });

  testWidgets('409 on stage change closes the sheet and shows lock', (
    tester,
  ) async {
    await pumpScreen(tester);
    applications
      ..changeStageError = const ConflictException()
      ..resultOnConflict = ApplicationResult.passed;

    await tester.tap(find.widgetWithText(TextButton, '단계 변경'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('처우 협의(오퍼)'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.text('단계 변경'), findsOneWidget); // Sheet closed.
    expect(
      find.text('이미 결과가 확정되어 단계를 바꾸지 못했어요. 최신 정보로 새로고침했어요.'),
      findsOneWidget,
    );
    expect(find.text('실무 면접에서 합격'), findsOneWidget);
  });

  testWidgets('delete asks first, then deletes', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    expect(find.text('지원 내역을 삭제할까요?'), findsOneWidget);
    expect(find.textContaining('면접 기록 2개가 함께 삭제되며'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();

    expect(applications.applications.map((a) => a.id), [2]);
    expect(await popped, ApplicationDetailOutcome.deleted);
  });

  testWidgets('edit opens form 06 and shows the saved values', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('지원 내역 수정'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '지원 내역 수정'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, '포지션 *'), '플랫폼 엔지니어');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationDetailScreen), findsOneWidget);
    expect(find.text('플랫폼 엔지니어'), findsOneWidget);
    expect(find.text('저장했어요'), findsOneWidget);
    expect(viewModel.outcome, ApplicationDetailOutcome.changed);
  });

  testWidgets('edit 404 switches to the not-found state', (tester) async {
    await pumpScreen(tester);
    applications.updateError = const NotFoundException();

    await tester.tap(find.byTooltip('지원 내역 수정'));
    await tester.pumpAndSettle();
    // Deleted elsewhere while the form is open.
    await applications.deleteApplication(1);
    await tester.enterText(find.widgetWithText(TextField, '포지션 *'), 'x');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.text('지원 내역을 찾을 수 없어요'), findsOneWidget);
  });

  testWidgets('면접 추가 opens form 08 with the next round', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('면접 추가'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, '면접 추가'), findsOneWidget);
    expect(find.widgetWithText(TextField, '3'), findsOneWidget);
    // 05's loaded list feeds the suggestion helper (decisions.md #57).
    expect(find.textContaining('다음 차수로 채웠어요'), findsOneWidget);

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationDetailScreen), findsOneWidget);
  });

  testWidgets('interview card opens 07; deleting there refreshes 05', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(InterviewCard).first); // 2차 (newest).
    await tester.pumpAndSettle();
    expect(find.byType(InterviewDetailScreen), findsOneWidget);
    expect(find.text('새벽소프트 · 백엔드 개발자 (Java/Spring)'), findsOneWidget);
    expect(find.text('2차 면접'), findsOneWidget);

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    expect(find.text('면접 기록을 삭제할까요?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationDetailScreen), findsOneWidget);
    expect(find.text('면접 기록을 삭제했어요'), findsOneWidget);
    expect(find.byType(InterviewCard), findsOneWidget);
    expect(find.text('면접 기록 1', findRichText: true), findsOneWidget);
  });

  testWidgets('a new interview opens 07 in place of the form', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('면접 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('대면'));
    await tester.tap(find.widgetWithText(PickerField, '날짜'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PickerField, '시간'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.byType(InterviewDetailScreen), findsOneWidget);
    expect(find.text('3차 면접'), findsOneWidget);
    expect(find.text('면접을 추가했어요'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationDetailScreen), findsOneWidget);
    expect(find.byType(InterviewCard), findsNWidgets(3));
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final id in [1, 2]) {
      testWidgets('follows a11y guidelines (id $id, $mode)', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpScreen(tester, id: id, themeMode: mode);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
