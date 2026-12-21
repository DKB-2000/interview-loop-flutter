import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/interview.dart';
import 'package:interview_loop/ui/core/forms/form_outcome.dart';
import 'package:interview_loop/ui/core/forms/form_widgets.dart';
import 'package:interview_loop/ui/interview_form/view_models/interview_form_view_model.dart';
import 'package:interview_loop/ui/interview_form/widgets/interview_form_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeInterviewRepository repository;
  late InterviewFormViewModel viewModel;
  late Future<FormOutcome<Interview>?> popped;

  Future<void> pumpForm(
    WidgetTester tester, {
    Interview? initial,
    ThemeMode themeMode = ThemeMode.light,
    bool focusReview = false,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = InterviewFormViewModel(
      interviewRepository: repository,
      applicationId: 1,
      initial: initial,
      suggestedRound: 3,
    );
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('home')), themeMode: themeMode),
    );
    popped = tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<FormOutcome<Interview>>(
            fullscreenDialog: true,
            builder: (_) => InterviewFormScreen(
              viewModel: viewModel,
              focusReview: focusReview,
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  Finder saveButton() => find.widgetWithText(TextButton, '저장');

  setUp(() {
    repository = FakeInterviewRepository(
      interviews: [
        testInterview(
          id: 5,
          round: 2,
          format: InterviewFormat.onsite,
          interviewedAt: DateTime(2026, 12, 13, 14, 30),
        ),
      ],
    );
  });

  testWidgets('create: suggested round, required errors', (tester) async {
    await pumpForm(tester);

    expect(find.text('면접 추가'), findsOneWidget);
    expect(find.widgetWithText(TextField, '3'), findsOneWidget);
    expect(find.byTooltip('면접 기록 삭제'), findsNothing);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('면접 형식을 선택해 주세요.'), findsOneWidget);
    expect(find.text('면접 날짜를 선택해 주세요.'), findsOneWidget);
    expect(find.text('면접 시간을 선택해 주세요.'), findsOneWidget);
    expect(repository.saveCalls, isEmpty);
  });

  testWidgets('create: pick format, date and time in Korean pickers, save', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('화상'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(PickerField, '날짜'));
    await tester.pumpAndSettle();
    expect(find.text('면접 날짜 선택'), findsOneWidget);
    await tester.tap(find.text('20').first);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(PickerField, '시간'));
    await tester.pumpAndSettle();
    expect(find.text('면접 시간 선택'), findsOneWidget);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, '면접 후기 (선택)'),
      '라이브 코딩 위주',
    );
    await tester.pump();
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    final outcome = await popped;
    expect(outcome, isA<FormSaved<Interview>>());
    final input = repository.saveCalls.single.input;
    final now = DateTime.now();
    expect(input.round, 3);
    expect(input.format, InterviewFormat.video);
    expect(input.interviewedAt.year, now.year);
    expect(input.interviewedAt.month, now.month);
    expect(input.interviewedAt.day, 20);
    expect(input.review, '라이브 코딩 위주');
  });

  testWidgets('round accepts digits only and must be at least 1', (
    tester,
  ) async {
    await pumpForm(tester);
    final round = find.widgetWithText(TextField, '면접 차수');

    await tester.enterText(round, '0');
    await tester.pump();
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('1 이상으로 입력해 주세요.'), findsOneWidget);
  });

  testWidgets('edit: prefilled, no delete action (it lives on 07)', (
    tester,
  ) async {
    await pumpForm(tester, initial: repository.interviews.single);

    expect(find.text('면접 기록 수정'), findsOneWidget);
    expect(find.text('2026.12.13 (일)'), findsOneWidget);
    expect(find.text('14:30'), findsOneWidget);
    expect(tester.widget<TextButton>(saveButton()).onPressed, isNull);
    expect(find.byTooltip('면접 기록 삭제'), findsNothing);
  });

  testWidgets('edit: focusReview focuses the review field', (tester) async {
    await pumpForm(
      tester,
      initial: repository.interviews.single,
      focusReview: true,
    );

    final review = tester.widget<TextField>(
      find.widgetWithText(TextField, '면접 후기 (선택)'),
    );
    expect(review.focusNode?.hasFocus, isTrue);
  });

  testWidgets('edit: changed values ask before leaving', (tester) async {
    await pumpForm(tester, initial: repository.interviews.single);

    await tester.tap(find.text('전화'));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop(); // System back.
    await tester.pumpAndSettle();

    expect(find.text('저장하지 않고 나갈까요?'), findsOneWidget);
  });

  testWidgets('survives 200 % text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpForm(tester, initial: repository.interviews.single);

    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final edit in [false, true]) {
      testWidgets('follows a11y guidelines (edit: $edit, $mode)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpForm(
          tester,
          initial: edit ? repository.interviews.single : null,
          themeMode: mode,
        );
        if (!edit) {
          await tester.tap(saveButton());
          await tester.pumpAndSettle();
        }

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
