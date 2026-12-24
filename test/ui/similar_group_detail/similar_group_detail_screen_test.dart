import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/similar_group.dart';
import 'package:interview_loop/ui/question_detail/widgets/question_detail_screen.dart';
import 'package:interview_loop/ui/repeated_question_detail/widgets/repeated_question_detail_screen.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:interview_loop/ui/similar_group_detail/view_models/similar_group_detail_view_model.dart';
import 'package:interview_loop/ui/similar_group_detail/widgets/similar_group_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeSimilarQuestionRepository similar;
  late FakeQuestionRepository questions;
  late SimilarGroupDetailViewModel viewModel;
  late Future<bool?> popped;

  Future<void> pumpScreen(
    WidgetTester tester, {
    SimilarGroup? initialGroup,
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = SimilarGroupDetailViewModel(
      groupId: 31,
      repository: similar,
      initialGroup: initialGroup,
    );
    addTearDown(viewModel.dispose);
    viewModel.load.execute().ignore();
    final routes = AppRoutes(
      dependencies: testDependencies(questions: questions, similar: similar),
    );
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('home')), themeMode: themeMode),
    );
    popped = tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<bool>(
            builder: (context) => SimilarGroupDetailScreen(
              viewModel: viewModel,
              onOpenMember: (member) => routes.openQuestion(
                context,
                questionId: member.question.questionId,
                interviewContext: testInterviewContext(
                  applicationId: member.question.applicationId,
                  interviewId: member.question.interviewId,
                  companyName: member.question.companyName,
                  round: member.question.round,
                  format: null,
                ),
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
      questions: [testQuestion(id: 21, content: '주문이 몰리면?')],
    );
    similar = FakeSimilarQuestionRepository(
      groupDetails: {
        31: SimilarGroupDetail(
          group: testSimilarGroup(),
          members: [
            testGroupMember(),
            testGroupMember(
              questionId: 22,
              companyName: '새벽소프트',
              position: '서버 개발자',
              content: '트래픽이 갑자기 10배로 늘면 어떤 순서로 대응하시겠어요?',
              rating: 2,
              interviewedAt: DateTime(2026, 12, 14, 10),
            ),
            testGroupMember(
              questionId: 23,
              companyName: '온결모빌리티',
              content: '접속자가 몰릴 때 가장 먼저 무엇을 확인하나요?',
              answer: null,
              rating: 2,
              categoryName: '전문 지식',
              interviewedAt: DateTime(2026, 12, 8, 10),
            ),
          ],
        ),
      },
    );
  });

  testWidgets('summary, notice and members with category lines', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.widgetWithText(AppBar, '비슷한 질문 묶음'), findsOneWidget);
    expect(find.text('트래픽이 갑자기 몰리면 어떻게 대응하나요?'), findsOneWidget);
    expect(find.text('4개 회사'), findsOneWidget);
    expect(find.text('질문 5개'), findsOneWidget);
    expect(find.text('내 평가 평균'), findsOneWidget);
    expect(find.text('2.6 · 보통'), findsOneWidget);
    expect(
      find.text('문장이 비슷한 질문끼리 묶은 후보예요. 다른 질문이 섞여 있을 수 있어요.'),
      findsOneWidget,
    );
    expect(find.text('묶인 질문 · 최근 면접 순'), findsOneWidget);
    final cards = tester.widgetList<CategoryQuestionCard>(
      find.byType(CategoryQuestionCard),
    );
    expect(cards.map((c) => c.item.questionId), [21, 22, 23]);
    expect(find.text('직무 질문 › 문제 해결 사례'), findsNWidgets(2));
    expect(find.text('직무 질문 › 전문 지식'), findsOneWidget);
    expect(find.text('1차 면접 · 2026.12.14 (월)'), findsOneWidget);
    expect(find.text('답변을 적지 않았어요'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(similar.groupDetailCalls, [31]);
  });

  testWidgets('member semantics include the category', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);

    expect(
      find.bySemanticsLabel(
        RegExp('^온결모빌리티, 백엔드 개발자, 1차 면접, .*직무 질문, 전문 지식\\. '),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('loading renders the summary from 11\'s card', (tester) async {
    similar.groupsGate = Completer<void>();
    await pumpScreen(
      tester,
      settle: false,
      initialGroup: testSimilarGroup(companyCount: 3, averageRating: 1.75),
    );

    expect(find.text('3개 회사'), findsOneWidget);
    expect(find.text('1.8 · 불만족'), findsOneWidget);
    expect(find.bySemanticsLabel('질문을 불러오는 중'), findsOneWidget);
    similar.groupsGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('4개 회사'), findsOneWidget);
  });

  testWidgets('404: stale group, back pops true so 11 refetches', (
    tester,
  ) async {
    similar.groupDetails = {};
    await pumpScreen(tester, initialGroup: testSimilarGroup());

    expect(find.text('묶음을 찾을 수 없어요'), findsOneWidget);
    expect(find.text('다시 계산되어 바뀌었을 수 있어요.'), findsOneWidget);
    expect(find.byType(CategoryQuestionCard), findsNothing);
    await tester.tap(find.text('반복 질문 목록으로'));
    await tester.pumpAndSettle();
    expect(await popped, isTrue);
  });

  testWidgets('empty group', (tester) async {
    similar.groupDetails = {
      31: SimilarGroupDetail(group: testSimilarGroup(), members: const []),
    };
    await pumpScreen(tester);

    expect(find.text('이 묶음에 남은 질문이 없어요'), findsOneWidget);
    expect(find.text('질문이 삭제되었거나 묶음이 다시 계산되었어요.'), findsOneWidget);
    await tester.tap(find.text('반복 질문 목록으로'));
    await tester.pumpAndSettle();
    expect(await popped, isTrue);
  });

  testWidgets('error with retry', (tester) async {
    similar.groupDetailError = const NetworkException();
    await pumpScreen(tester);

    expect(find.text('질문을 불러오지 못했어요'), findsOneWidget);
    similar.groupDetailError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryQuestionCard), findsNWidgets(3));
  });

  testWidgets('no average: the rating part is left out', (tester) async {
    similar.groupDetails = {
      31: SimilarGroupDetail(
        group: testSimilarGroup(averageRating: null),
        members: [testGroupMember()],
      ),
    };
    await pumpScreen(tester);

    expect(find.text('내 평가 평균'), findsNothing);
    expect(find.text('질문 5개'), findsOneWidget);
  });

  testWidgets('member opens 09 without pager or link card', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(CategoryQuestionCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(QuestionDetailScreen), findsOneWidget);
    expect(find.text('이전 질문'), findsNothing);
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
