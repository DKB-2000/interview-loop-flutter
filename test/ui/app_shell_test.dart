import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/ui/app.dart';
import 'package:interview_loop/ui/application_detail/widgets/application_detail_screen.dart';
import 'package:interview_loop/ui/application_list/widgets/application_card.dart';
import 'package:interview_loop/ui/repeated_questions/widgets/repeated_questions_screen.dart';
import 'package:interview_loop/ui/settings/widgets/licenses_screen.dart';
import 'package:interview_loop/ui/settings/widgets/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/fakes.dart';
import '../testing/models.dart';

void main() {
  late FakeApplicationRepository applications;
  late FakeRepeatedQuestionRepository repeated;
  late FakeSimilarQuestionRepository similar;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      InterviewLoopApp(
        dependencies: testDependencies(
          applications: applications,
          interviews: FakeInterviewRepository(interviews: [testInterview()]),
          repeated: repeated,
          similar: similar,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    applications = FakeApplicationRepository(
      applications: [testApplication(id: 1)],
    );
    repeated = FakeRepeatedQuestionRepository(
      repeated: [testRepeatedCategory()],
    );
    similar = FakeSimilarQuestionRepository(groups: [testSimilarGroup()]);
  });

  testWidgets('shell shows four tabs and the application list', (tester) async {
    await pumpApp(tester);

    final bar = find.byType(NavigationBar);
    for (final label in ['지원 내역', '반복 질문', '약점 노트', '설정']) {
      expect(
        find.descendant(of: bar, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(find.byType(ApplicationCard), findsOneWidget);
  });

  testWidgets('반복 질문 loads on first visit and on re-select; the list '
      'stays alive', (tester) async {
    await pumpApp(tester);
    expect(repeated.listCalls, isEmpty); // Lazy.

    await tester.tap(find.text('반복 질문'));
    await tester.pumpAndSettle();
    expect(find.byType(RepeatedQuestionsScreen), findsOneWidget);
    expect(find.text('이직 사유'), findsOneWidget);
    expect(repeated.listCalls, hasLength(1));

    await tester.tap(find.text('반복 질문').last);
    await tester.pumpAndSettle();
    expect(repeated.listCalls, hasLength(2));

    await tester.tap(find.text('약점 노트'));
    await tester.pumpAndSettle();
    expect(find.text('준비 중이에요'), findsOneWidget);

    await tester.tap(find.text('지원 내역').last);
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationCard), findsOneWidget);
    expect(applications.listCalls, hasLength(1));
  });

  testWidgets('card opens detail without the NavigationBar; back refreshes '
      'after a change', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byType(ApplicationCard));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationDetailScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // Change the result, then go back: the list reloads page 0.
    await tester.tap(find.widgetWithText(TextButton, '결과 변경'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('불합격').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '저장'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(applications.listCalls, hasLength(2));
    expect(applications.listCalls.last.page, 0);
  });

  testWidgets('지원 추가 creates an application and opens its detail', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('지원 추가'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '지원 내역 추가'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, '회사명 *'), '이음헬스케어');
    await tester.enterText(
      find.widgetWithText(TextField, '포지션 *'),
      'Android 개발자',
    );
    final chip = find.widgetWithText(ChoiceChip, '헤드헌터');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '저장'));
    await tester.pumpAndSettle();

    // The form was replaced by the new application's detail screen.
    expect(find.byType(ApplicationDetailScreen), findsOneWidget);
    expect(find.text('이음헬스케어'), findsOneWidget);
    expect(find.text('지원 내역을 추가했어요'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Back on the list, which reloaded and shows the new card.
    expect(find.byType(ApplicationDetailScreen), findsNothing);
    expect(find.byType(ApplicationCard), findsNWidgets(2));
    expect(applications.listCalls, hasLength(2));
  });

  testWidgets('re-selecting 반복 질문 refetches the visible view', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('반복 질문'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('비슷한 질문'));
    await tester.pumpAndSettle();
    expect(similar.groupsCalls, 1);

    await tester.tap(find.text('반복 질문').last);
    await tester.pumpAndSettle();
    expect(similar.groupsCalls, 2);
    expect(repeated.listCalls, hasLength(1));

    // The segment survives a tab switch.
    await tester.tap(find.text('지원 내역').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('반복 질문').last);
    await tester.pumpAndSettle();
    expect(find.text('트래픽이 갑자기 몰리면 어떻게 대응하나요?'), findsOneWidget);
  });

  testWidgets('설정 tab; licenses page is pushed without the NavigationBar', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('설정'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('준비 중이에요'), findsNothing);
    expect(find.text('0.1.0 (3)'), findsOneWidget);

    await tester.tap(find.text('오픈소스 라이선스'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensesScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
