import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/ui/question_detail/widgets/question_detail_screen.dart';
import 'package:interview_loop/ui/shell/app_routes.dart';
import 'package:interview_loop/ui/weakness_note/view_models/weakness_note_view_model.dart';
import 'package:interview_loop/ui/weakness_note/widgets/weakness_note_card.dart';
import 'package:interview_loop/ui/weakness_note/widgets/weakness_note_screen.dart';
import 'package:interview_loop/utils/result.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeWeaknessNoteRepository repository;
  late FakeQuestionRepository questions;
  late WeaknessNoteViewModel viewModel;

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = WeaknessNoteViewModel(
      repository: repository,
      clock: () => DateTime(2026, 12, 20),
    );
    addTearDown(viewModel.dispose);
    viewModel.refresh().ignore();
    final routes = AppRoutes(
      dependencies: testDependencies(questions: questions),
    );
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => WeaknessNoteScreen(
            viewModel: viewModel,
            onOpenQuestion: (note) => routes.openWeaknessNote(context, note),
            onGoToApplications: () {},
          ),
        ),
        themeMode: themeMode,
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  Finder card(int id) => find.byKey(ValueKey(id));
  Finder toggleOf(int id) => find.descendant(
    of: card(id),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );

  /// The test font is wider than Pretendard, so the row may need scrolling.
  Future<void> selectSegment(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  List<int> cardIds(WidgetTester tester) => tester
      .widgetList<WeaknessNoteCard>(find.byType(WeaknessNoteCard))
      .map((c) => c.note.question.questionId)
      .toList();

  setUp(() {
    repository = FakeWeaknessNoteRepository(notes: testWeaknessNotes());
    questions = FakeQuestionRepository(
      questions: [testQuestion(id: 1, content: '이직하려는 이유가 무엇인가요?')],
    );
  });

  testWidgets('준비 전 (frame 1): summary, segments, cards', (tester) async {
    await pumpScreen(tester);

    expect(find.text('6개 중 2개 준비 완료'), findsOneWidget);
    expect(find.text('자기 평가 1~2점인 질문이 자동으로 모여요.'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      closeTo(1 / 3, 0.001),
    );
    for (final label in ['준비 전 4', '준비 완료 2', '전체 6', '반복 많은 순']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(cardIds(tester).take(2), [1, 2]);
    Finder inFirst(String text) =>
        find.descendant(of: card(1), matching: find.text(text));
    expect(inFirst('2 · 불만족'), findsOneWidget);
    expect(inFirst('4개 회사'), findsOneWidget);
    expect(inFirst('최근: 새벽소프트 · 2차 면접 · 12.14'), findsOneWidget);
    expect(inFirst('준비 완료로 표시'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('one company: no repeat badge; other year: full date', (
    tester,
  ) async {
    repository.notes = [
      testWeaknessNote(interviewedAt: DateTime(2025, 12, 14)),
    ];
    await pumpScreen(tester);
    expect(find.textContaining('개 회사'), findsNothing);
    expect(find.textContaining('2025.12.14'), findsOneWidget);
  });

  testWidgets('segments and the sort sheet', (tester) async {
    await pumpScreen(tester);
    await selectSegment(tester, '준비 완료 2');
    expect(cardIds(tester), [5, 6]);
    expect(find.widgetWithText(FilledButton, '준비 완료'), findsNWidgets(2));

    await selectSegment(tester, '준비 전 4');
    await tester.tap(find.text('반복 많은 순'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('평가 낮은 순'));
    await tester.pumpAndSettle();
    expect(find.text('평가 낮은 순'), findsOneWidget);
    expect(cardIds(tester).first, 3);
    expect(repository.listCalls, 1);
  });

  testWidgets('marking done moves the card; 실행 취소 brings it back', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.tap(toggleOf(1));
    await tester.pumpAndSettle();

    expect(find.text('‘이직하려는 이유가…’를 준비 완료로 옮겼어요'), findsOneWidget);
    expect(find.text('6개 중 3개 준비 완료'), findsOneWidget);
    expect(card(1), findsNothing);

    await tester.tap(find.text('실행 취소'));
    await tester.pumpAndSettle();
    expect(card(1), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(repository.prepareCalls, [(1, true), (1, false)]);
  });

  testWidgets('the SnackBar leaves after 10 seconds', (tester) async {
    await pumpScreen(tester);
    await tester.tap(toggleOf(1));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 9));
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('준비 완료 button moves the card back to 준비 전', (tester) async {
    repository.notes = [testWeaknessNote(content: '짧은 질문', prepared: true)];
    await pumpScreen(tester);
    await selectSegment(tester, '전체 1');
    await tester.tap(toggleOf(1));
    await tester.pumpAndSettle();
    expect(find.text('‘짧은 질문’를 준비 전으로 옮겼어요'), findsOneWidget);
    expect(find.text('준비 완료로 표시'), findsOneWidget);
  });

  testWidgets('a failed toggle restores the card; 다시 시도 saves it', (
    tester,
  ) async {
    repository.prepareError = const NetworkException();
    await pumpScreen(tester);
    await tester.tap(toggleOf(1));
    await tester.pumpAndSettle();
    expect(card(1), findsOneWidget);
    expect(find.text('저장하지 못했어요'), findsOneWidget);
    expect(find.text('실행 취소'), findsNothing);

    repository.prepareError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(card(1), findsNothing);
    expect(find.textContaining('준비 완료로 옮겼어요'), findsOneWidget);
  });

  testWidgets('404 on a toggle removes the card', (tester) async {
    await pumpScreen(tester);
    repository.notes = repository.notes
        .where((n) => n.question.questionId != 1)
        .toList();
    await tester.tap(toggleOf(1));
    await tester.pumpAndSettle();
    expect(find.text('이미 삭제된 질문이에요'), findsOneWidget);
    expect(find.text('전체 5'), findsOneWidget);
    expect(card(1), findsNothing);
  });

  testWidgets('quick taps on different cards save both; the last SnackBar '
      'is the only one', (tester) async {
    await pumpScreen(tester);
    await tester.tap(toggleOf(2));
    await tester.tap(toggleOf(1));
    await tester.pumpAndSettle();
    expect(repository.prepareCalls, [(2, true), (1, true)]);
    expect(find.text('준비 완료 4'), findsOneWidget);
    expect(find.textContaining('‘이직하려는'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(card(3))).hideCurrentSnackBar();
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing); // Nothing was queued.
  });

  testWidgets('a double tap does not mark the card that moved up', (
    tester,
  ) async {
    // Same height, so 2's button lands exactly where 1's was.
    repository.notes = [
      testWeaknessNote(companyCount: 4),
      testWeaknessNote(questionId: 2, companyCount: 3),
    ];
    await pumpScreen(tester);
    final position = tester.getCenter(toggleOf(1));
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getCenter(toggleOf(2)), position);
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 300));
    expect(repository.prepareCalls, [(1, true)]);

    await tester.tapAt(position); // A deliberate tap.
    await tester.pumpAndSettle();
    expect(repository.prepareCalls, [(1, true), (2, true)]);
  });

  testWidgets('repeated taps on one card in 전체 keep the last state', (
    tester,
  ) async {
    await pumpScreen(tester);
    await selectSegment(tester, '전체 6');
    final save = Completer<Result<void>>();
    repository.prepareHandler = (_, _) => save.future;
    for (var i = 0; i < 4; i++) {
      await tester.tap(toggleOf(1));
      await tester.pump();
    }
    save.complete(const Result.ok(null));
    await tester.pumpAndSettle();
    expect(repository.prepareCalls, [(1, true), (1, false)]);
    expect(viewModel.doneCount, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the card opens 09 without a pager; back reloads', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.tap(find.text('이직하려는 이유가 무엇인가요?'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestionDetailScreen), findsOneWidget);
    expect(questions.getCalls, [1]);
    expect(find.byIcon(Icons.chevron_right), findsNothing);

    // Re-rated to 3: the server leaves it out.
    repository.notes = repository.notes
        .where((n) => n.question.questionId != 1)
        .toList();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(repository.listCalls, 2);
    expect(card(1), findsNothing);
    expect(find.text('5개 중 2개 준비 완료'), findsOneWidget);
  });

  testWidgets('pull to refresh', (tester) async {
    await pumpScreen(tester);
    await tester.fling(card(1), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(repository.listCalls, 2);
  });

  testWidgets('empty (frame 4): no summary, no controls', (tester) async {
    repository.notes = [];
    await pumpScreen(tester);
    expect(find.text('약점 노트가 비어 있어요'), findsOneWidget);
    expect(find.text('지원 내역으로 가기'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(SegmentedButton<PrepFilter>), findsNothing);
  });

  testWidgets('all done (frame 5): the button shows 준비 완료', (tester) async {
    repository.notes = [testWeaknessNote(prepared: true)];
    await pumpScreen(tester);
    expect(find.text('1개 모두 준비 완료'), findsOneWidget);
    expect(find.text('준비할 질문을 모두 끝냈어요'), findsOneWidget);
    expect(find.text('반복 많은 순'), findsNothing);
    await tester.tap(find.text('준비 완료 목록 보기'));
    await tester.pumpAndSettle();
    expect(cardIds(tester), [1]);
  });

  testWidgets('준비 완료 with none', (tester) async {
    repository.notes = [testWeaknessNote()];
    await pumpScreen(tester);
    await selectSegment(tester, '준비 완료 0');
    expect(find.text('아직 준비 완료한 질문이 없어요'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.widgetWithText(OutlinedButton, '준비 완료 목록 보기'), findsNothing);
  });

  testWidgets('loading (frame 6), error (frame 7), retry', (tester) async {
    final gate = Completer<void>();
    repository
      ..listGate = gate
      ..listError = const NetworkException();
    await pumpScreen(tester, settle: false);
    expect(find.bySemanticsLabel('약점 노트를 불러오는 중'), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('약점 노트를 불러오지 못했어요'), findsOneWidget);
    repository.listError = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(card(1), findsOneWidget);
  });

  testWidgets('semantics: summary, card body and toggle', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('준비 현황: 6개 중 2개 준비 완료')),
      isSemantics(value: '33%', hint: '자기 평가 1~2점인 질문이 자동으로 모여요.'),
    );
    expect(
      find.bySemanticsLabel(
        '이직하려는 이유가 무엇인가요?. 자기 평가 2점 불만족. 4개 회사. '
        '최근 새벽소프트 2차 면접 12월 14일. 질문 기록 열기',
      ),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(toggleOf(1)),
      isSemantics(label: '준비 완료로 표시', isButton: true, hasTapAction: true),
    );

    await selectSegment(tester, '준비 완료 2');
    expect(
      tester.getSemantics(find.bySemanticsLabel('준비 완료됨').first),
      isSemantics(isButton: true, hasTapAction: true, onTapHint: '준비 전으로 되돌리기'),
    );
    handle.dispose();
  });

  testWidgets('large text: chips instead of segments', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(SegmentedButton<PrepFilter>), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, '준비 완료 2'));
    await tester.pumpAndSettle();
    expect(viewModel.filter, PrepFilter.done);
    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('follows a11y guidelines ($mode)', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(tester, themeMode: mode);
      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await check();
      viewModel.selectFilter(PrepFilter.all); // Both kinds of buttons.
      await tester.pumpAndSettle();
      await tester.tap(toggleOf(1));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(SnackBarAction)).height,
        greaterThanOrEqualTo(48),
      );
      await check();
      handle.dispose();
    });
  }
}
