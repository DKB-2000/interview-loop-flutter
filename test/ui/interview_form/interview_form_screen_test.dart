import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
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

  /// Batch 4 sample "today" (decisions.md #62): Monday 2026-12-21.
  DateTime today() => DateTime(2026, 12, 21, 9, 40);

  /// 새벽소프트: 1차 화상 12.09 14:00, 2차 대면 12.14 10:30.
  List<Interview> existing() => [
    testInterview(id: 4, round: 1, interviewedAt: DateTime(2026, 12, 9, 14)),
    testInterview(
      id: 5,
      round: 2,
      format: InterviewFormat.onsite,
      interviewedAt: DateTime(2026, 12, 14, 10, 30),
    ),
  ];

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
      existingInterviews: initial == null ? existing() : null,
      clock: today,
    );
    addTearDown(viewModel.dispose);
    if (initial != null) viewModel.loadExistingInterviews.execute().ignore();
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
              companyName: '새벽소프트',
              position: '백엔드 개발자',
              focusReview: focusReview,
              clock: today,
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  Finder saveButton() => find.widgetWithText(TextButton, '저장');
  Finder roundField() => find.byWidgetPredicate(
    (w) => w is TextField && w.textAlign == TextAlign.center,
  );

  Future<void> pickTime(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(PickerField, '시간'));
    await tester.pumpAndSettle();
    expect(find.text('면접 시간 선택'), findsOneWidget);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
  }

  setUp(() {
    repository = FakeInterviewRepository(interviews: existing());
  });

  testWidgets('create: defaults, suggestion helper, context line', (
    tester,
  ) async {
    await pumpForm(tester);

    expect(find.widgetWithText(AppBar, '면접 추가'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('새벽소프트 · 백엔드 개발자'), findsOneWidget);
    expect(find.text('면접 차수 *'), findsOneWidget);
    expect(tester.widget<TextField>(roundField()).controller!.text, '3');
    expect(find.text('지난 면접(2차 · 2026.12.14) 다음 차수로 채웠어요'), findsOneWidget);
    expect(find.text('2026.12.21 (월)'), findsOneWidget);
    expect(find.text('선택'), findsOneWidget); // time placeholder
    expect(find.text('선택 안 함'), findsOneWidget); // format summary
    expect(find.text('0 / 2,000'), findsOneWidget);
  });

  testWidgets('create: untouched form closes without asking', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('작성한 내용을 버릴까요?'), findsNothing);
    expect(await popped, isNull);
  });

  testWidgets('create: 저장 marks errors with server copy and a count', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('확인이 필요한 항목이 2개 있어요.'), findsOneWidget);
    expect(find.text('면접 형식은 필수입니다.'), findsOneWidget);
    expect(find.text('면접 시간을 선택하세요.'), findsOneWidget);
    expect(repository.saveCalls, isEmpty);
  });

  testWidgets('stepper: same round shows a neutral notice, saving allowed', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.byTooltip('차수 줄이기'));
    await tester.pumpAndSettle();

    expect(viewModel.roundText, '2');
    expect(tester.widget<TextField>(roundField()).controller!.text, '2');
    expect(
      find.text('이미 2차 면접 기록이 있어요 (2026.12.14). 그대로 저장하면 2차 기록이 하나 더 생겨요.'),
      findsOneWidget,
    );
    expect(find.textContaining('다음 차수로 채웠어요'), findsNothing);

    await tester.tap(find.text('대면'));
    await pickTime(tester);
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(await popped, isA<FormSaved<Interview>>());
    expect(repository.saveCalls.single.input.round, 2);
  });

  testWidgets('create: pick format and time (24-hour), save local time', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('화상'));
    await tester.pumpAndSettle();
    expect(find.text('화상'), findsNWidgets(2)); // segment + summary
    await pickTime(tester);
    expect(find.text('09:00'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, '면접 후기'),
      '라이브 코딩 위주',
    );
    await tester.pump();
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(await popped, isA<FormSaved<Interview>>());
    final input = repository.saveCalls.single.input;
    expect(input.round, 3);
    expect(input.format, InterviewFormat.video);
    expect(input.interviewedAt, DateTime(2026, 12, 21, 9));
    expect(input.review, '라이브 코딩 위주');
  });

  testWidgets('round 0 shows the server message', (tester) async {
    await pumpForm(tester);

    await tester.enterText(roundField(), '0');
    await tester.pump();
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('면접 차수는 1 이상이어야 합니다.'), findsOneWidget);
  });

  testWidgets('server 400 errors land on the fields', (tester) async {
    repository.createError = const ValidationException(
      fieldErrors: {'review': '면접 후기는 2000자 이하로 입력하세요.'},
    );
    await pumpForm(tester);
    await tester.tap(find.text('전화'));
    await pickTime(tester);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('면접 후기는 2000자 이하로 입력하세요.'), findsOneWidget);
    expect(find.text('확인이 필요한 항목이 1개 있어요.'), findsOneWidget);
  });

  testWidgets('network failure keeps the form with a retry SnackBar', (
    tester,
  ) async {
    repository.createError = const NetworkException();
    await pumpForm(tester);
    await tester.tap(find.text('전화'));
    await pickTime(tester);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('저장하지 못했어요'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, '다시 시도'), findsOneWidget);
    expect(find.byType(InterviewFormScreen), findsOneWidget);
  });

  testWidgets('404 pops as target missing', (tester) async {
    repository.createError = const NotFoundException();
    await pumpForm(tester);
    await tester.tap(find.text('전화'));
    await pickTime(tester);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(await popped, isA<FormTargetMissing<Interview>>());
  });

  testWidgets('edit: prefilled, no helper, needs a change', (tester) async {
    await pumpForm(tester, initial: repository.interviews.last);

    expect(find.widgetWithText(AppBar, '면접 수정'), findsOneWidget);
    expect(find.text('2026.12.14 (월)'), findsOneWidget);
    expect(find.text('10:30'), findsOneWidget);
    expect(find.textContaining('다음 차수로 채웠어요'), findsNothing);
    expect(tester.widget<TextButton>(saveButton()).onPressed, isNull);
    expect(find.byTooltip('면접 기록 삭제'), findsNothing);

    // The background list feeds the same-round notice.
    await tester.tap(find.byTooltip('차수 줄이기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('이미 1차 면접 기록이 있어요'), findsOneWidget);
  });

  testWidgets('edit: focusReview focuses the review field', (tester) async {
    await pumpForm(
      tester,
      initial: repository.interviews.last,
      focusReview: true,
    );

    final review = tester.widget<TextField>(
      find.widgetWithText(TextField, '면접 후기'),
    );
    expect(review.focusNode?.hasFocus, isTrue);
  });

  testWidgets('edit: changed values ask with the edit copy', (tester) async {
    await pumpForm(tester, initial: repository.interviews.last);

    await tester.tap(find.text('전화'));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop(); // System back.
    await tester.pumpAndSettle();

    expect(find.text('수정한 내용을 버릴까요?'), findsOneWidget);
    expect(find.text('계속 수정'), findsOneWidget);
  });

  testWidgets('200 % text: date and time stack, no overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpForm(tester, initial: repository.interviews.last);

    final date = tester.getTopLeft(find.widgetWithText(PickerField, '날짜'));
    final time = tester.getTopLeft(find.widgetWithText(PickerField, '시간'));
    expect(time.dy, greaterThan(date.dy));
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
          initial: edit ? repository.interviews.last : null,
          themeMode: mode,
        );
        if (edit) {
          await tester.tap(find.byTooltip('차수 줄이기'));
        } else {
          await tester.tap(saveButton());
        }
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
